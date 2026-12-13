using System;
using System.Data;
using System.Data.SqlClient;   // NuGet: System.Data.SqlClient (needed on .NET 6+)
using System.Text;
using System.Windows.Forms;

namespace Real_Time_Chat_Application_3836__4031_
{
    public static class Session
    {
        public static int UserId;
        public static string UserName, FullName, Role;
        public static bool IsAdmin => Role == "Admin";
        public static void Clear() { UserId = 0; UserName = FullName = Role = null; }
    }

    public static class Db
    {
        // Change Server to your instance, e.g. .\SQLEXPRESS or localhost
        const string ConnStr =
            @"Server=.;Database=Real_Time_Chat_Application;Trusted_Connection=True;";

        // Runs a stored procedure. Returns any result set; PRINT messages and errors go to msg.
        public static DataTable Run(string proc, out string msg, params (string name, object value)[] ps)
        {
            var sb = new StringBuilder();
            var dt = new DataTable();
            try
            {
                using (var con = new SqlConnection(ConnStr))
                using (var cmd = new SqlCommand(proc, con) { CommandType = CommandType.StoredProcedure })
                {
                    foreach (var p in ps)
                        cmd.Parameters.AddWithValue(p.name, p.value ?? DBNull.Value);
                    con.InfoMessage += (s, e) => sb.AppendLine(e.Message);
                    using (var da = new SqlDataAdapter(cmd)) da.Fill(dt);
                }
            }
            catch (SqlException ex) { sb.AppendLine("Database error: " + ex.Message); }
            catch (Exception ex) { sb.AppendLine("Error: " + ex.Message); }
            msg = sb.ToString().Trim();
            return dt;
        }

        public static bool Ok(string msg) => msg.IndexOf("successful", StringComparison.OrdinalIgnoreCase) >= 0;

        public static void Show(string msg)
        {
            if (string.IsNullOrWhiteSpace(msg)) return;
            MessageBox.Show(msg, "Result", MessageBoxButtons.OK,
                Ok(msg) ? MessageBoxIcon.Information : MessageBoxIcon.Warning);
        }
    }

    public static class Nav
    {
        public static void Open<T>(Form current, Action<T> init = null) where T : Form, new()
        {
            var f = new T();
            init?.Invoke(f);
            f.FormClosed += (s, e) => Application.Exit();
            f.Show();
            current.Hide();
        }

        public static void Logout(Form current)
        {
            // FIX: procedure name is sp_UserLogout (was sp_Logout)
            Db.Run("sp_UserLogout", out _, ("@user_id", Session.UserId));
            Session.Clear();
            Open<Login_Form>(current);
        }
    }
}