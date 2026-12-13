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
    public partial class DashBoard : Form
    {
        public DashBoard()
        {
            InitializeComponent();
            btnRegisterUser.Click += (s, e) => Nav.Open<Register_Form>(this);
            btnCreateGroup.Click += (s, e) => Nav.Open<Create_Group_Form>(this);
            btnSendMessage.Click += (s, e) => Nav.Open<NewMessage_Form>(this);
            btnReportUser.Click += (s, e) => Nav.Open<Reports>(this, f => f.PresetType = "User Report");
            btnReportGroup.Click += (s, e) => Nav.Open<Reports>(this, f => f.PresetType = "Group Report");
            btnLogout.Click += (s, e) => Nav.Logout(this);
            Load += (s, e) => Text = "Dashboard - " + Session.FullName;
        }
    }
}
