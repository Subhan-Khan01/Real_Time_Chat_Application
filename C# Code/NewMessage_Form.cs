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
    public partial class NewMessage_Form : Form
    {
        public NewMessage_Form()
        {
            InitializeComponent();
            dgvChat.ReadOnly = true;
            dgvChat.AllowUserToAddRows = false;

            Load += (s, e) =>
            {
                var dt = Db.Run("sp_GetUsers", out string msg, ("@exclude_id", Session.UserId));
                cmbContact.DisplayMember = "display";
                cmbContact.ValueMember = "User_id";
                cmbContact.DataSource = dt;
                cmbContact.SelectedIndex = -1;
            };
            cmbContact.SelectedIndexChanged += (s, e) => LoadChat();
            btnSend.Click += BtnSend_Click;
            btnUnsend.Click += BtnUnsend_Click;
            btnDashboard.Click += (s, e) => Nav.Open<DashBoard>(this);
            btnLogout.Click += (s, e) => Nav.Logout(this);
        }

        int? Contact() => cmbContact.SelectedValue is int id ? id : (int?)null;

        void LoadChat()
        {
            if (Contact() == null) { dgvChat.DataSource = null; return; }
            dgvChat.DataSource = Db.Run("sp_GetChatHistory", out _,
                ("@user1", Session.UserId), ("@user2", Contact().Value));
        }

        void BtnSend_Click(object sender, EventArgs e)
        {
            if (Contact() == null) { MessageBox.Show("Select a contact."); return; }
            if (txtMessage.Text.Trim() == "") { MessageBox.Show("Message cannot be empty."); return; }
            if (txtMessage.Text.Length > 8000) { MessageBox.Show("Message too long."); return; }

            Db.Run("sp_SendMessage", out string msg,
                ("@sender_id", Session.UserId), ("@receiver_id", Contact().Value),
                ("@message_text", txtMessage.Text.Trim()));
            if (Db.Ok(msg)) { txtMessage.Clear(); LoadChat(); } else Db.Show(msg);
        }

        void BtnUnsend_Click(object sender, EventArgs e)
        {
            if (Contact() == null) { MessageBox.Show("Select a contact."); return; }
            Db.Run("sp_UnsendMessage", out string msg,
                ("@sender_id", Session.UserId), ("@receiver_id", Contact().Value));
            Db.Show(msg);
            LoadChat();
        }
        private void NewMessage_Form_Load(object sender, EventArgs e)
        {
        }
    }
}
