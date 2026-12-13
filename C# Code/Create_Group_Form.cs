
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace Real_Time_Chat_Application_3836__4031_
{
    public partial class Create_Group_Form : Form
    {
        public Create_Group_Form()
        {
            InitializeComponent();

            Load += (s, e) =>
            {
                var dt = Db.Run("sp_GetUsers", out _, ("@exclude_id", Session.UserId));
                cmbMember.DisplayMember = "display";
                cmbMember.ValueMember = "User_id";
                cmbMember.DataSource = dt;
                cmbMember.SelectedIndex = -1;
            };

            btnCreateGroup.Click += BtnCreateGroup_Click;
            btnDashboard.Click += (s, e) => Nav.Open<DashBoard>(this);
            btnLogout.Click += (s, e) => Nav.Logout(this);
        }

        void BtnCreateGroup_Click(object sender, EventArgs e)
        {
            if (txtGroupName.Text.Trim() == "")
            {
                MessageBox.Show("Group name is required.");
                return;
            }

            if (!(cmbMember.SelectedValue is int memberId))
            {
                MessageBox.Show("Select a member.");
                return;
            }

            var dt = Db.Run("sp_CreateGroup", out string msg,
                ("@group_name", txtGroupName.Text.Trim()),
                ("@description", txtDescription.Text.Trim()),
                ("@created_by", Session.UserId));

            if (dt.Rows.Count == 0)
            {
                Db.Show(msg);
                return;
            }

            int gid = Convert.ToInt32(dt.Rows[0]["group_id"]);

            Db.Run("sp_AddUserToGroup", out _,
                ("@group_id", gid),
                ("@user_id", Session.UserId),
                ("@member_role", "admin"));

            Db.Run("sp_AddUserToGroup", out string msg2,
                ("@group_id", gid),
                ("@user_id", memberId),
                ("@member_role", "member"));

            MessageBox.Show(Db.Ok(msg2)
                ? "Group created and member added."
                : msg2);

            txtGroupName.Clear();
            txtDescription.Clear();
            cmbMember.SelectedIndex = -1;
        }

        private void label3_Click(object sender, EventArgs e)
        {
        }

        private void Create_Group_Form_Load(object sender, EventArgs e)
        {
        }
    }
}
