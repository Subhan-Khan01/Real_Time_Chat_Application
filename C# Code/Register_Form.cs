using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace Real_Time_Chat_Application_3836__4031_
{
    public partial class Register_Form : Form
    {
        int selectedId = 0;

        public Register_Form()
        {
            InitializeComponent();
            txtPassword.UseSystemPasswordChar = true;
            dgvUsers.ReadOnly = true;
            dgvUsers.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            dgvUsers.AllowUserToAddRows = false;

            Load += (s, e) => { btnUpdate.Enabled = btnDelete.Enabled = Session.IsAdmin; LoadUsers(""); };
            btnRegister.Click += BtnRegister_Click;
            btnUpdate.Click += BtnUpdate_Click;
            btnDelete.Click += BtnDelete_Click;
            btnSearch.Click += (s, e) => LoadUsers(txtSearch.Text.Trim());
            dgvUsers.CellClick += DgvUsers_CellClick;
            btnDashboard.Click += (s, e) => Nav.Open<DashBoard>(this);
            btnLogout.Click += (s, e) => Nav.Logout(this);
        }

        void LoadUsers(string keyword)
        {
            dgvUsers.DataSource = Db.Run("sp_SearchUsers", out string msg, ("@keyword", keyword));
            if (msg != "") MessageBox.Show(msg);
        }

        bool ValidateInput()
        {
            if (txtUserName.Text.Trim().Length < 3) { MessageBox.Show("Username must be at least 3 characters."); return false; }
            if (txtPassword.Text.Length < 6) { MessageBox.Show("Password must be at least 6 characters."); return false; }
            if (txtFullName.Text.Trim() == "") { MessageBox.Show("Full name is required."); return false; }
            if (!Regex.IsMatch(txtEmail.Text.Trim(), @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
            { MessageBox.Show("Enter a valid email."); return false; }
            if (!Regex.IsMatch(txtPhone.Text.Trim(), @"^\d{7,15}$"))
            { MessageBox.Show("Phone must be 7-15 digits."); return false; }
            return true;
        }

        void BtnRegister_Click(object sender, EventArgs e)
        {
            if (!ValidateInput()) return;
            Db.Run("sp_RegisterUser", out string msg,
                ("@username", txtUserName.Text.Trim()), ("@password", txtPassword.Text),
                ("@fullname", txtFullName.Text.Trim()), ("@email", txtEmail.Text.Trim()),
                ("@phone", txtPhone.Text.Trim()));
            Db.Show(msg);
            if (Db.Ok(msg)) { ClearFields(); LoadUsers(""); }
        }

        void BtnUpdate_Click(object sender, EventArgs e)
        {
            if (selectedId == 0) { MessageBox.Show("Select a user from the grid first."); return; }
            if (!ValidateInput()) return;
            Db.Run("sp_UpdateUserProfile", out string msg,
                ("@userid", selectedId), ("@username", txtUserName.Text.Trim()),
                ("@password", txtPassword.Text), ("@fullname", txtFullName.Text.Trim()),
                ("@email", txtEmail.Text.Trim()), ("@phone", txtPhone.Text.Trim()));
            Db.Show(msg);
            if (Db.Ok(msg)) { ClearFields(); LoadUsers(""); }
        }

        void BtnDelete_Click(object sender, EventArgs e)
        {
            if (selectedId == 0) { MessageBox.Show("Select a user from the grid first."); return; }
            if (selectedId == Session.UserId) { MessageBox.Show("You cannot delete your own account."); return; }
            if (MessageBox.Show("Delete this user?", "Confirm", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            Db.Run("sp_DeleteUser", out string msg, ("@userid", selectedId));
            Db.Show(msg);
            if (Db.Ok(msg)) { ClearFields(); LoadUsers(""); }
        }

        void DgvUsers_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0) return;
            var r = dgvUsers.Rows[e.RowIndex];
            selectedId = Convert.ToInt32(r.Cells["User_id"].Value);
            txtUserName.Text = r.Cells["User_name"].Value.ToString();
            txtFullName.Text = r.Cells["full_name"].Value.ToString();
            txtEmail.Text = r.Cells["email"].Value.ToString();
            txtPhone.Text = r.Cells["Phone"].Value.ToString();
            txtPassword.Clear();   // enter a new password to update
        }

        void ClearFields()
        {
            selectedId = 0;
            txtUserName.Clear(); txtPassword.Clear(); txtFullName.Clear();
            txtEmail.Clear(); txtPhone.Clear();
        }
    }
}
