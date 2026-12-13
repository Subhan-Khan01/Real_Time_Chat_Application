using System;
using System.Data;
using System.Windows.Forms;

namespace Real_Time_Chat_Application_3836__4031_
{
    public partial class Login_Form : Form
    {
        public Login_Form()
        {
            InitializeComponent();
            txtPassword.UseSystemPasswordChar = true;
            btnLogin.Click += BtnLogin_Click;
        }

        void BtnLogin_Click(object sender, EventArgs e)
        {
            if (txtUserName.Text.Trim() == "" || txtPassword.Text == "")
            { MessageBox.Show("Enter username and password."); return; }

            var dt = Db.Run("sp_UserLogin", out string msg,
                ("@username", txtUserName.Text.Trim()), ("@password", txtPassword.Text));

            if (dt.Rows.Count == 0) { Db.Show(msg); return; }

            Session.UserId = Convert.ToInt32(dt.Rows[0]["User_id"]);
            Session.UserName = dt.Rows[0]["User_name"].ToString();
            Session.FullName = dt.Rows[0]["full_name"].ToString();
            Session.Role = dt.Rows[0]["role"].ToString();
            Nav.Open<DashBoard>(this);
        }
        private void label1_Click(object sender, EventArgs e)
        {
        }

        private void textBox1_TextChanged(object sender, EventArgs e)
        {
        }

        private void btnLogin_Click_1(object sender, EventArgs e)
        {

        }
    }
}