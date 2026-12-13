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
    public partial class Reports : Form
    {
        public string PresetType;

        public Reports()
        {
            InitializeComponent();
            cmbReportType.DropDownStyle = ComboBoxStyle.DropDownList;
            cmbReportType.Items.AddRange(new object[] { "User Report", "Group Report", "Message Report", "Other" });
            dgvReports.ReadOnly = true;
            dgvReports.AllowUserToAddRows = false;

            Load += (s, e) =>
            {
                if (PresetType != null) cmbReportType.SelectedItem = PresetType;
                LoadReports();
            };
            btnReport.Click += BtnReport_Click;
            btnDashboard.Click += (s, e) => Nav.Open<DashBoard>(this);
            btnLogout.Click += (s, e) => Nav.Logout(this);
        }

        void LoadReports()
        {
            object uid = Session.IsAdmin ? null : (object)Session.UserId;
            dgvReports.DataSource = Db.Run("sp_GetReports", out _, ("@user_id", uid));
        }

        void BtnReport_Click(object sender, EventArgs e)
        {
            if (cmbReportType.SelectedItem == null) { MessageBox.Show("Select a report type."); return; }
            if (txtReportMessage.Text.Trim().Length < 5) { MessageBox.Show("Describe the issue (min 5 characters)."); return; }

            Db.Run("sp_CreateReport", out string msg,
                ("@generated_by", Session.UserId),
                ("@report_type", cmbReportType.SelectedItem.ToString()),
                ("@report_message", txtReportMessage.Text.Trim()));
            Db.Show(msg);
            if (Db.Ok(msg)) { txtReportMessage.Clear(); LoadReports(); }
        }
        private void label2_Click(object sender, EventArgs e)
        {
        }

        private void richTextBox1_TextChanged(object sender, EventArgs e)
        {
        }
    }
}

