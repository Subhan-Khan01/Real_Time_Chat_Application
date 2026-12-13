namespace Real_Time_Chat_Application_3836__4031_
{
    partial class DashBoard
    {
        /// <summary>
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Windows Form Designer generated code

        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            this.panel1 = new System.Windows.Forms.Panel();
            this.label1 = new System.Windows.Forms.Label();
            this.btnRegisterUser = new System.Windows.Forms.Button();
            this.btnCreateGroup = new System.Windows.Forms.Button();
            this.btnSendMessage = new System.Windows.Forms.Button();
            this.btnReportUser = new System.Windows.Forms.Button();
            this.btnReportGroup = new System.Windows.Forms.Button();
            this.panel2 = new System.Windows.Forms.Panel();
            this.btnLogout = new System.Windows.Forms.Button();
            this.panel1.SuspendLayout();
            this.SuspendLayout();
            // 
            // panel1
            // 
            this.panel1.BackColor = System.Drawing.SystemColors.ActiveCaption;
            this.panel1.Controls.Add(this.label1);
            this.panel1.Location = new System.Drawing.Point(12, 12);
            this.panel1.Name = "panel1";
            this.panel1.Size = new System.Drawing.Size(1510, 192);
            this.panel1.TabIndex = 0;
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Font = new System.Drawing.Font("Microsoft Sans Serif", 22.125F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label1.Location = new System.Drawing.Point(533, 60);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(412, 67);
            this.label1.TabIndex = 0;
            this.label1.Text = "DASHBOARD";
            // 
            // btnRegisterUser
            // 
            this.btnRegisterUser.BackColor = System.Drawing.SystemColors.ActiveCaption;
            this.btnRegisterUser.Location = new System.Drawing.Point(301, 340);
            this.btnRegisterUser.Name = "btnRegisterUser";
            this.btnRegisterUser.Size = new System.Drawing.Size(301, 128);
            this.btnRegisterUser.TabIndex = 1;
            this.btnRegisterUser.Text = "Register User";
            this.btnRegisterUser.UseVisualStyleBackColor = false;
            // 
            // btnCreateGroup
            // 
            this.btnCreateGroup.BackColor = System.Drawing.SystemColors.ActiveCaption;
            this.btnCreateGroup.Location = new System.Drawing.Point(624, 340);
            this.btnCreateGroup.Name = "btnCreateGroup";
            this.btnCreateGroup.Size = new System.Drawing.Size(271, 128);
            this.btnCreateGroup.TabIndex = 2;
            this.btnCreateGroup.Text = "Create Group";
            this.btnCreateGroup.UseVisualStyleBackColor = false;
            // 
            // btnSendMessage
            // 
            this.btnSendMessage.BackColor = System.Drawing.SystemColors.ActiveCaption;
            this.btnSendMessage.Location = new System.Drawing.Point(917, 340);
            this.btnSendMessage.Name = "btnSendMessage";
            this.btnSendMessage.Size = new System.Drawing.Size(296, 128);
            this.btnSendMessage.TabIndex = 3;
            this.btnSendMessage.Text = "Send Message To";
            this.btnSendMessage.UseVisualStyleBackColor = false;
            // 
            // btnReportUser
            // 
            this.btnReportUser.BackColor = System.Drawing.SystemColors.ActiveCaption;
            this.btnReportUser.Location = new System.Drawing.Point(301, 566);
            this.btnReportUser.Name = "btnReportUser";
            this.btnReportUser.Size = new System.Drawing.Size(301, 111);
            this.btnReportUser.TabIndex = 4;
            this.btnReportUser.Text = "Report User";
            this.btnReportUser.UseVisualStyleBackColor = false;
            // 
            // btnReportGroup
            // 
            this.btnReportGroup.BackColor = System.Drawing.SystemColors.ActiveCaption;
            this.btnReportGroup.Location = new System.Drawing.Point(639, 566);
            this.btnReportGroup.Name = "btnReportGroup";
            this.btnReportGroup.Size = new System.Drawing.Size(256, 111);
            this.btnReportGroup.TabIndex = 5;
            this.btnReportGroup.Text = "Report Group";
            this.btnReportGroup.UseVisualStyleBackColor = false;
            // 
            // panel2
            // 
            this.panel2.BackColor = System.Drawing.SystemColors.ActiveCaption;
            this.panel2.Location = new System.Drawing.Point(-2, 812);
            this.panel2.Name = "panel2";
            this.panel2.Size = new System.Drawing.Size(1510, 402);
            this.panel2.TabIndex = 1;
            // 
            // btnLogout
            // 
            this.btnLogout.BackColor = System.Drawing.SystemColors.ActiveCaption;
            this.btnLogout.Location = new System.Drawing.Point(917, 566);
            this.btnLogout.Name = "btnLogout";
            this.btnLogout.Size = new System.Drawing.Size(301, 111);
            this.btnLogout.TabIndex = 6;
            this.btnLogout.Text = "LogOut";
            this.btnLogout.UseVisualStyleBackColor = false;
            // 
            // DashBoard
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(12F, 25F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(1520, 1226);
            this.Controls.Add(this.btnLogout);
            this.Controls.Add(this.panel2);
            this.Controls.Add(this.btnReportGroup);
            this.Controls.Add(this.btnReportUser);
            this.Controls.Add(this.btnSendMessage);
            this.Controls.Add(this.btnCreateGroup);
            this.Controls.Add(this.btnRegisterUser);
            this.Controls.Add(this.panel1);
            this.Name = "DashBoard";
            this.Text = "DashBoard";
            this.panel1.ResumeLayout(false);
            this.panel1.PerformLayout();
            this.ResumeLayout(false);

        }

        #endregion

        private System.Windows.Forms.Panel panel1;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.Button btnRegisterUser;
        private System.Windows.Forms.Button btnCreateGroup;
        private System.Windows.Forms.Button btnSendMessage;
        private System.Windows.Forms.Button btnReportUser;
        private System.Windows.Forms.Button btnReportGroup;
        private System.Windows.Forms.Panel panel2;
        private System.Windows.Forms.Button btnLogout;
    }
}