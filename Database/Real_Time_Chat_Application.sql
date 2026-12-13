

CREATE DATABASE Real_Time_Chat_Application;
GO

USE Real_Time_Chat_Application;
GO

/* ============================================================
   1. TABLES (with primary keys, foreign keys and constraints)
   ============================================================ */

CREATE TABLE Users (
    User_id    INT IDENTITY(1,1) PRIMARY KEY,
    User_name  VARCHAR(50)  NOT NULL UNIQUE,
    Password   VARCHAR(255) NOT NULL,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(100) UNIQUE,
    Phone      VARCHAR(20),
    role       VARCHAR(10)  NOT NULL CHECK (role IN ('Admin', 'user')),
    status     VARCHAR(10)  NOT NULL CHECK (status IN ('online', 'offline')),
    created_at DATETIME     NOT NULL DEFAULT GETDATE()
);

CREATE TABLE Login_Session (
    Session_id  INT IDENTITY(1,1) PRIMARY KEY,
    User_id     INT NOT NULL FOREIGN KEY REFERENCES Users(User_id),
    login_time  DATETIME NOT NULL DEFAULT GETDATE(),
    logout_time DATETIME NULL
);

CREATE TABLE Groups (
    group_id     INT IDENTITY(1,1) PRIMARY KEY,
    group_name   VARCHAR(100) NOT NULL,
    description  VARCHAR(5000),
    created_by   INT NOT NULL FOREIGN KEY REFERENCES Users(User_id),
    Created_Date DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE Group_Member (
    group_member_id INT IDENTITY(1,1) PRIMARY KEY,
    group_id        INT NOT NULL FOREIGN KEY REFERENCES Groups(group_id),
    User_id         INT NOT NULL FOREIGN KEY REFERENCES Users(User_id),
    member_role     VARCHAR(20) NOT NULL DEFAULT 'member',
    JoinDate        DATETIME NOT NULL DEFAULT GETDATE(),
    UNIQUE (group_id, User_id)          -- same user cannot join a group twice
);

CREATE TABLE Group_Message (
    group_message_id INT IDENTITY(1,1) PRIMARY KEY,
    group_id         INT NOT NULL FOREIGN KEY REFERENCES Groups(group_id),
    sender_id        INT NOT NULL FOREIGN KEY REFERENCES Users(User_id),
    message_txt      VARCHAR(5000) NOT NULL,
    send_time        DATETIME NOT NULL DEFAULT GETDATE(),
    is_deleted       BIT NOT NULL DEFAULT 0
);

CREATE TABLE Message (
    message_id   INT IDENTITY(1,1) PRIMARY KEY,
    sender_id    INT NOT NULL FOREIGN KEY REFERENCES Users(User_id),
    receiver_id  INT NOT NULL FOREIGN KEY REFERENCES Users(User_id),
    message_text VARCHAR(8000) NOT NULL,
    send_time    DATETIME NOT NULL DEFAULT GETDATE(),
    status       VARCHAR(10) NOT NULL DEFAULT 'sent' CHECK (status IN ('sent', 'read')),
    is_deleted   BIT NOT NULL DEFAULT 0
);

CREATE TABLE Report (
    report_id      INT IDENTITY(1,1) PRIMARY KEY,
    generated_by   INT NOT NULL FOREIGN KEY REFERENCES Users(User_id),
    report_type    VARCHAR(50),
    from_date      DATE,
    to_date        DATE,
    generated_to   INT NULL FOREIGN KEY REFERENCES Users(User_id),
    generated_Date DATETIME NOT NULL DEFAULT GETDATE(),
    message_id     INT NULL FOREIGN KEY REFERENCES Message(message_id),
    report_message VARCHAR(5000) NULL            -- text written on the Reports form
);

CREATE TABLE User_Audit (
    audit_id    INT IDENTITY(1,1) PRIMARY KEY,
    user_id     INT,
    user_name   VARCHAR(50),
    action      VARCHAR(20),
    action_time DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* ============================================================
   2. SAMPLE DATA
   ============================================================ */

INSERT INTO Users (User_name, Password, full_name, email, Phone, role, status) VALUES
('ali_admin',   'pass123',    'Ali Khan',    'ali@gmail.com',    '03001234567', 'Admin', 'online'),
('sara_user',   'sara@123',   'Sara Ahmed',  'sara@gmail.com',   '03011234567', 'user',  'online'),
('umer_user',   'umer@123',   'Umer Farooq', 'umer@gmail.com',   '03021234567', 'user',  'offline'),
('ayesha_user', 'ayesha@123', 'Ayesha Noor', 'ayesha@gmail.com', '03031234567', 'user',  'online'),
('bilal_user',  'bilal@123',  'Bilal Aslam', 'bilal@gmail.com',  '03041234567', 'user',  'offline');

INSERT INTO Login_Session (User_id, login_time, logout_time) VALUES
(1, '2025-05-10 09:00', '2025-05-10 11:00'),
(2, '2025-05-10 09:30', '2025-05-10 10:30'),
(3, '2025-05-10 10:00', NULL),
(4, '2025-05-11 08:00', '2025-05-11 09:00'),
(5, '2025-05-11 08:30', '2025-05-11 09:15');

INSERT INTO Report (generated_by, report_type, from_date, to_date, generated_to) VALUES
(1, 'Monthly Active Users', '2025-04-01', '2025-04-30', 2),
(1, 'Spam Messages',        '2025-04-01', '2025-04-30', 3),
(1, 'Group Activity',       '2025-05-01', '2025-05-10', 4),
(1, 'Login Report',         '2025-05-01', '2025-05-11', 2),
(1, 'User Status',          '2025-05-01', '2025-05-11', 5);

INSERT INTO Groups (group_name, description, created_by) VALUES
('CS Final Project', 'Final year project discussion', 1),
('Friends Gang',     'All friends chatting',          2),
('Office Work',      'Official work group',           1),
('Family Group',     'Family chat',                   4),
('Gaming Squad',     'PUBG Players',                  5);

INSERT INTO Group_Member (group_id, User_id, member_role) VALUES
(1, 1, 'admin'), (1, 2, 'member'), (1, 3, 'member'),
(2, 2, 'admin'), (2, 4, 'member'),
(3, 1, 'admin'),
(4, 4, 'admin'),
(5, 5, 'admin');

INSERT INTO Group_Message (group_id, sender_id, message_txt, is_deleted) VALUES
(1, 1, 'Guys project report submit kar di hai!', 0),
(1, 2, 'Yes sir, done.', 0),
(2, 2, 'Kahan ho sab?', 0),
(2, 4, 'Ghar pe hu', 0),
(1, 3, 'Mujhe file nahi mili', 0);

INSERT INTO Message (sender_id, receiver_id, message_text, status) VALUES
(1, 2, 'As-salamu Alaikum Sara', 'read'),
(2, 1, 'Walaikum Salam Ali bhai', 'read'),
(3, 5, 'Bilal game pe aao',       'sent'),
(4, 2, 'Sara kal milte hain',     'sent'),
(2, 4, 'Ok done, 5pm pe',         'read');
GO

/* ============================================================
   3. STORED PROCEDURES
   (A stored procedure is a saved query. Run it with EXEC.)
   ============================================================ */

-- 1. Register a new user
CREATE PROCEDURE sp_RegisterUser
    @username VARCHAR(50),
    @password VARCHAR(255),
    @fullname VARCHAR(100),
    @email    VARCHAR(100),
    @phone    VARCHAR(20)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Users WHERE User_name = @username)
    BEGIN
        PRINT 'Username already exists';
        RETURN;
    END

    INSERT INTO Users (User_name, Password, full_name, email, Phone, role, status)
    VALUES (@username, @password, @fullname, @email, @phone, 'user', 'offline');

    PRINT 'User registered successfully';

    SELECT User_id, User_name, full_name, email, Phone, role, status
    FROM Users
    WHERE User_id = SCOPE_IDENTITY();
END;
GO

-- 2. Login (the trigger trg_Login_SetOnline sets the user online)
CREATE PROCEDURE sp_UserLogin
    @username VARCHAR(50),
    @password VARCHAR(255)
AS
BEGIN
    DECLARE @uid INT;

    SELECT @uid = User_id FROM Users WHERE User_name = @username;

    IF @uid IS NULL
    BEGIN
        PRINT 'User name does not exist';
        RETURN;
    END

    -- COLLATE ..._CS_AS makes the password check case-sensitive
    IF EXISTS (SELECT 1 FROM Users
               WHERE User_id = @uid
                 AND Password COLLATE Latin1_General_CS_AS = @password)
    BEGIN
        INSERT INTO Login_Session (User_id) VALUES (@uid);
        PRINT 'Login successful';

        SELECT User_id, User_name, full_name, role
        FROM Users
        WHERE User_id = @uid;
    END
    ELSE
    BEGIN
        PRINT 'Password is incorrect';
    END
END;
GO

-- 3. Logout (the trigger trg_Logout_SetOffline sets the user offline)
CREATE PROCEDURE sp_UserLogout
    @user_id INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Login_Session
                   WHERE User_id = @user_id AND logout_time IS NULL)
    BEGIN
        PRINT 'No active session found';
        RETURN;
    END

    UPDATE Login_Session
    SET logout_time = GETDATE()
    WHERE User_id = @user_id AND logout_time IS NULL;

    PRINT 'Logout successful';
END;
GO

-- 4. Update user profile
CREATE PROCEDURE sp_UpdateUserProfile
    @userid   INT,
    @username VARCHAR(50),
    @password VARCHAR(255),
    @fullname VARCHAR(100),
    @email    VARCHAR(100),
    @phone    VARCHAR(20)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @userid)
    BEGIN
        PRINT 'User not found';
        RETURN;
    END

    UPDATE Users
    SET User_name = @username,
        Password  = @password,
        full_name = @fullname,
        email     = @email,
        Phone     = @phone
    WHERE User_id = @userid;

    PRINT 'User profile updated successfully';
END;
GO

-- 5. Delete a user
CREATE PROCEDURE sp_DeleteUser
    @userid INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @userid)
    BEGIN
        PRINT 'User does not exist';
        RETURN;
    END

    -- TRY/CATCH: if the delete fails, we show a friendly message
    BEGIN TRY
        DELETE FROM Users WHERE User_id = @userid;
        PRINT 'User deleted successfully';
    END TRY
    BEGIN CATCH
        -- error 547 = user still has messages, groups, etc.
        IF ERROR_NUMBER() = 547
            PRINT 'Cannot delete user because related records exist';
        ELSE
            PRINT 'Something went wrong while deleting the user';
    END CATCH
END;
GO

-- 6. Send a private message
CREATE PROCEDURE sp_SendMessage
    @sender_id    INT,
    @receiver_id  INT,
    @message_text VARCHAR(8000)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @sender_id)
    BEGIN
        PRINT 'Sender does not exist';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @receiver_id)
    BEGIN
        PRINT 'Receiver does not exist';
        RETURN;
    END

    IF @sender_id = @receiver_id
    BEGIN
        PRINT 'Cannot send message to yourself';
        RETURN;
    END

    IF @message_text IS NULL OR LEN(LTRIM(RTRIM(@message_text))) = 0
    BEGIN
        PRINT 'Message cannot be empty';
        RETURN;
    END

    INSERT INTO Message (sender_id, receiver_id, message_text, send_time, status, is_deleted)
    VALUES (@sender_id, @receiver_id, @message_text, GETDATE(), 'sent', 0);

    PRINT 'Message sent successfully';

    SELECT * FROM Message WHERE message_id = SCOPE_IDENTITY();
END;
GO

-- 7. Get chat between two users
CREATE PROCEDURE sp_GetChatHistory
    @user1 INT,
    @user2 INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @user1)
    BEGIN
        PRINT 'First user does not exist';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @user2)
    BEGIN
        PRINT 'Second user does not exist';
        RETURN;
    END

    SELECT message_id, sender_id, receiver_id, message_text, send_time, status
    FROM Message
    WHERE ((sender_id = @user1 AND receiver_id = @user2)
        OR (sender_id = @user2 AND receiver_id = @user1))
      AND is_deleted = 0
    ORDER BY send_time;
END;
GO

-- 8. Create a group (the trigger trg_Group_AddCreator adds the creator as admin)
CREATE PROCEDURE sp_CreateGroup
    @group_name  VARCHAR(100),
    @description VARCHAR(5000),
    @created_by  INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @created_by)
    BEGIN
        PRINT 'Creator does not exist';
        RETURN;
    END

    IF @group_name IS NULL OR LEN(LTRIM(RTRIM(@group_name))) = 0
    BEGIN
        PRINT 'Group name cannot be empty';
        RETURN;
    END

    INSERT INTO Groups (group_name, description, created_by)
    VALUES (@group_name, @description, @created_by);

    PRINT 'Group created successfully';

    SELECT * FROM Groups WHERE group_id = SCOPE_IDENTITY();
END;
GO

-- 9. Add a user to a group
CREATE PROCEDURE sp_AddUserToGroup
    @group_id    INT,
    @user_id     INT,
    @member_role VARCHAR(20) = 'member'
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Groups WHERE group_id = @group_id)
    BEGIN
        PRINT 'Group does not exist';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @user_id)
    BEGIN
        PRINT 'User does not exist';
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM Group_Member WHERE group_id = @group_id AND User_id = @user_id)
    BEGIN
        PRINT 'User is already a member of this group';
        RETURN;
    END

    IF @member_role IS NULL OR LEN(LTRIM(RTRIM(@member_role))) = 0
    BEGIN
        PRINT 'Member role cannot be empty';
        RETURN;
    END

    INSERT INTO Group_Member (group_id, User_id, member_role)
    VALUES (@group_id, @user_id, @member_role);

    PRINT 'User added to group successfully';
END;
GO

-- 10. Create a report (about a user or about a message)
CREATE PROCEDURE sp_CreateReport
    @generated_by   INT,
    @report_type    VARCHAR(50),
    @generated_to   INT  = NULL,
    @message_id     INT  = NULL,
    @from_date      DATE = NULL,
    @to_date        DATE = NULL,
    @report_message VARCHAR(5000) = NULL
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @generated_by)
    BEGIN
        PRINT 'Reporting user does not exist';
        RETURN;
    END

    IF @report_type IS NULL OR @report_type NOT IN ('User Report', 'Message Report')
    BEGIN
        PRINT 'Invalid report type';
        RETURN;
    END

    IF @report_type = 'User Report'
       AND (@generated_to IS NULL
            OR NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @generated_to))
    BEGIN
        PRINT 'Reported user does not exist';
        RETURN;
    END

    IF @report_type = 'Message Report'
       AND (@message_id IS NULL
            OR NOT EXISTS (SELECT 1 FROM Message WHERE message_id = @message_id))
    BEGIN
        PRINT 'Reported message does not exist';
        RETURN;
    END

    IF @from_date IS NOT NULL AND @to_date IS NOT NULL AND @from_date > @to_date
    BEGIN
        PRINT 'From date cannot be later than to date';
        RETURN;
    END

    INSERT INTO Report (generated_by, report_type, from_date, to_date,
                        generated_to, message_id, report_message)
    VALUES (@generated_by, @report_type, @from_date, @to_date,
            @generated_to, @message_id, @report_message);

    PRINT 'Report created successfully';
END;
GO

-- 11. Change a user's status (online / offline)
CREATE PROCEDURE sp_UpdateUserStatus
    @user_id INT,
    @status  VARCHAR(10)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @user_id)
    BEGIN
        PRINT 'User does not exist';
        RETURN;
    END

    IF @status IS NULL OR @status NOT IN ('online', 'offline')
    BEGIN
        PRINT 'Status must be online or offline';
        RETURN;
    END

    UPDATE Users SET status = @status WHERE User_id = @user_id;

    PRINT 'User status updated successfully';

    SELECT User_id, User_name, status FROM Users WHERE User_id = @user_id;
END;
GO

-- 12. Send a group message (only members can send)
CREATE PROCEDURE sp_SendGroupMessage
    @group_id  INT,
    @sender_id INT,
    @message   VARCHAR(5000)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Group_Member
                   WHERE group_id = @group_id AND User_id = @sender_id)
    BEGIN
        PRINT 'Sender is not a member of this group';
        RETURN;
    END

    IF @message IS NULL OR LEN(LTRIM(RTRIM(@message))) = 0
    BEGIN
        PRINT 'Message cannot be empty';
        RETURN;
    END

    INSERT INTO Group_Message (group_id, sender_id, message_txt)
    VALUES (@group_id, @sender_id, @message);

    PRINT 'Group message sent';
END;
GO

-- 13. Show all messages of a group
CREATE PROCEDURE sp_GetGroupMessages
    @group_id INT
AS
BEGIN
    SELECT gm.group_message_id, u.full_name AS sender, gm.message_txt, gm.send_time
    FROM Group_Message gm
    JOIN Users u ON u.User_id = gm.sender_id
    WHERE gm.group_id = @group_id AND gm.is_deleted = 0
    ORDER BY gm.send_time;
END;
GO

-- 14. Delete a message (only the sender can delete it)
CREATE PROCEDURE sp_DeleteMessage
    @message_id INT,
    @user_id    INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Message
                   WHERE message_id = @message_id AND sender_id = @user_id)
    BEGIN
        PRINT 'Message not found or you are not the sender';
        RETURN;
    END

    UPDATE Message SET is_deleted = 1 WHERE message_id = @message_id;

    PRINT 'Message deleted';
END;
GO

-- 15. Mark messages as read
CREATE PROCEDURE sp_MarkMessagesRead
    @receiver_id INT,
    @sender_id   INT
AS
BEGIN
    UPDATE Message
    SET status = 'read'
    WHERE receiver_id = @receiver_id
      AND sender_id   = @sender_id
      AND status      = 'sent';

    PRINT 'Messages marked as read';
END;
GO

-- 16. Remove a user from a group
CREATE PROCEDURE sp_RemoveUserFromGroup
    @group_id INT,
    @user_id  INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Group_Member
                   WHERE group_id = @group_id AND User_id = @user_id)
    BEGIN
        PRINT 'User is not a member of this group';
        RETURN;
    END

    DELETE FROM Group_Member WHERE group_id = @group_id AND User_id = @user_id;

    PRINT 'User removed from group';
END;
GO

-- 17. Show online users
CREATE PROCEDURE sp_GetOnlineUsers
AS
BEGIN
    SELECT User_id, User_name, full_name
    FROM Users
    WHERE status = 'online';
END;
GO

-- 18. Search users by name, email or phone (used by the Register User form)
CREATE PROCEDURE sp_SearchUsers
    @keyword VARCHAR(100) = NULL
AS
BEGIN
    SELECT User_id, User_name, full_name, email, Phone, role, status
    FROM Users
    WHERE @keyword IS NULL
       OR User_name LIKE '%' + @keyword + '%'
       OR full_name LIKE '%' + @keyword + '%'
       OR email     LIKE '%' + @keyword + '%'
       OR Phone     LIKE '%' + @keyword + '%';
END;
GO

-- 19. Fill the contact dropdown (name + phone, hides the logged-in user)
CREATE PROCEDURE sp_GetUsers
    @exclude_id INT = NULL
AS
BEGIN
    SELECT User_id,
           full_name + ' (' + ISNULL(Phone, 'no phone') + ')' AS display
    FROM Users
    WHERE @exclude_id IS NULL OR User_id <> @exclude_id
    ORDER BY full_name;
END;
GO

-- 20. Unsend: hides the last message sent to the selected contact
CREATE PROCEDURE sp_UnsendMessage
    @sender_id   INT,
    @receiver_id INT
AS
BEGIN
    DECLARE @mid INT;

    SELECT TOP 1 @mid = message_id
    FROM Message
    WHERE sender_id = @sender_id
      AND receiver_id = @receiver_id
      AND is_deleted = 0
    ORDER BY send_time DESC;

    IF @mid IS NULL
    BEGIN
        PRINT 'No message to unsend';
        RETURN;
    END

    UPDATE Message SET is_deleted = 1 WHERE message_id = @mid;

    PRINT 'Message unsent successfully';
END;
GO

-- 21. Only an admin can promote or demote a user
CREATE PROCEDURE sp_ChangeUserRole
    @admin_id INT,
    @user_id  INT,
    @new_role VARCHAR(10)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @admin_id AND role = 'Admin')
    BEGIN
        PRINT 'Only admin can change roles';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @user_id)
    BEGIN
        PRINT 'User does not exist';
        RETURN;
    END

    IF @new_role NOT IN ('Admin', 'user')
    BEGIN
        PRINT 'Role must be Admin or user';
        RETURN;
    END

    UPDATE Users SET role = @new_role WHERE User_id = @user_id;

    PRINT 'Role updated successfully';
END;
GO

/* ============================================================
   4. FUNCTIONS
   (A function returns a value or a table. Use it inside SELECT.)
   ============================================================ */

-- Number of unread messages of a user (returns one number)
CREATE FUNCTION dbo.fn_GetUnreadCount (@user_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @cnt INT;

    SELECT @cnt = COUNT(*)
    FROM Message
    WHERE receiver_id = @user_id
      AND status = 'sent'
      AND is_deleted = 0;

    RETURN @cnt;
END;
GO

-- Number of messages a user has sent (returns one number)
CREATE FUNCTION dbo.fn_GetMessageCount (@user_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @cnt INT;

    SELECT @cnt = COUNT(*)
    FROM Message
    WHERE sender_id = @user_id
      AND is_deleted = 0;

    RETURN @cnt;
END;
GO

-- Number of members in a group (returns one number)
CREATE FUNCTION dbo.fn_GetGroupMemberCount (@group_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @cnt INT;

    SELECT @cnt = COUNT(*)
    FROM Group_Member
    WHERE group_id = @group_id;

    RETURN @cnt;
END;
GO

-- All groups that a user belongs to (returns a table)
CREATE FUNCTION dbo.fn_GetUserGroups (@user_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT g.group_id, g.group_name, gm.member_role, gm.JoinDate
    FROM Group_Member gm
    JOIN Groups g ON g.group_id = gm.group_id
    WHERE gm.User_id = @user_id
);
GO

/* ============================================================
   5. VIEWS
   (A view is a saved SELECT. Use it like a table.)
   ============================================================ */

-- Private messages with sender and receiver names
CREATE VIEW vw_MessageDetails
AS
SELECT m.message_id,
       s.full_name AS sender,
       r.full_name AS receiver,
       m.message_text,
       m.send_time,
       m.status
FROM Message m
JOIN Users s ON s.User_id = m.sender_id
JOIN Users r ON r.User_id = m.receiver_id
WHERE m.is_deleted = 0;
GO

-- Users who are online
CREATE VIEW vw_OnlineUsers
AS
SELECT User_id, User_name, full_name, Phone
FROM Users
WHERE status = 'online';
GO

-- Members of every group
CREATE VIEW vw_GroupMembers
AS
SELECT g.group_id, g.group_name, u.full_name AS member_name, gm.member_role, gm.JoinDate
FROM Group_Member gm
JOIN Groups g ON g.group_id = gm.group_id
JOIN Users u  ON u.User_id  = gm.User_id;
GO

-- Group messages with group and sender names
CREATE VIEW vw_GroupMessageDetails
AS
SELECT gm.group_message_id,
       g.group_name,
       u.full_name AS sender,
       gm.message_txt,
       gm.send_time
FROM Group_Message gm
JOIN Groups g ON g.group_id = gm.group_id
JOIN Users u  ON u.User_id  = gm.sender_id
WHERE gm.is_deleted = 0;
GO

-- Reports with names
CREATE VIEW vw_ReportDetails
AS
SELECT r.report_id,
       r.report_type,
       a.full_name AS generated_by,
       b.full_name AS generated_to,
       r.from_date,
       r.to_date,
       r.message_id,
       r.report_message,
       r.generated_Date
FROM Report r
JOIN Users a ON a.User_id = r.generated_by
LEFT JOIN Users b ON b.User_id = r.generated_to;
GO

/* ============================================================
   6. TRIGGERS
   (A trigger runs automatically when data changes.
    "inserted" = the new rows, "deleted" = the removed rows.)
   ============================================================ */

-- Save a record when a user is added
CREATE TRIGGER trg_User_Insert_Audit
ON Users
AFTER INSERT
AS
BEGIN
    INSERT INTO User_Audit (user_id, user_name, action)
    SELECT User_id, User_name, 'INSERT' FROM inserted;
END;
GO

-- Save a record when a user is deleted
CREATE TRIGGER trg_User_Delete_Audit
ON Users
AFTER DELETE
AS
BEGIN
    INSERT INTO User_Audit (user_id, user_name, action)
    SELECT User_id, User_name, 'DELETE' FROM deleted;
END;
GO

-- When a login session starts, set the user online
CREATE TRIGGER trg_Login_SetOnline
ON Login_Session
AFTER INSERT
AS
BEGIN
    UPDATE Users
    SET status = 'online'
    WHERE User_id IN (SELECT User_id FROM inserted);
END;
GO

-- When a session ends, set the user offline
-- (but stay online if the user still has another open session)
CREATE TRIGGER trg_Logout_SetOffline
ON Login_Session
AFTER UPDATE
AS
BEGIN
    IF UPDATE(logout_time)
    BEGIN
        UPDATE Users
        SET status = CASE
                        WHEN EXISTS (SELECT 1 FROM Login_Session ls
                                     WHERE ls.User_id = Users.User_id
                                       AND ls.logout_time IS NULL)
                        THEN 'online'
                        ELSE 'offline'
                     END
        WHERE User_id IN (SELECT User_id FROM inserted
                          WHERE logout_time IS NOT NULL);
    END
END;
GO

-- Deleting a message only hides it (soft delete)
CREATE TRIGGER trg_Message_SoftDelete
ON Message
INSTEAD OF DELETE
AS
BEGIN
    UPDATE Message
    SET is_deleted = 1
    WHERE message_id IN (SELECT message_id FROM deleted);
END;
GO

-- When a group is created, add its creator as admin
CREATE TRIGGER trg_Group_AddCreator
ON Groups
AFTER INSERT
AS
BEGIN
    INSERT INTO Group_Member (group_id, User_id, member_role)
    SELECT i.group_id, i.created_by, 'admin'
    FROM inserted i
    WHERE NOT EXISTS (SELECT 1 FROM Group_Member gm
                      WHERE gm.group_id = i.group_id
                        AND gm.User_id  = i.created_by);
END;
GO

/* ============================================================
   7. CURSOR PROCEDURES
   (A cursor goes through rows one by one, like a loop.)
   Steps: DECLARE -> OPEN -> FETCH in a WHILE loop -> CLOSE -> DEALLOCATE
   ============================================================ */

-- Show every user as Available / Not Available
CREATE PROCEDURE sp_Cursor_UserStatusList
AS
BEGIN
    DECLARE @id INT, @name VARCHAR(100), @user_status VARCHAR(10);
    DECLARE @result TABLE (User_id INT, full_name VARCHAR(100), status_text VARCHAR(30));

    DECLARE user_cursor CURSOR FOR
        SELECT User_id, full_name, status FROM Users;

    OPEN user_cursor;
    FETCH NEXT FROM user_cursor INTO @id, @name, @user_status;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @user_status = 'online'
            INSERT INTO @result VALUES (@id, @name, 'Available');
        ELSE
            INSERT INTO @result VALUES (@id, @name, 'Not Available');

        FETCH NEXT FROM user_cursor INTO @id, @name, @user_status;
    END

    CLOSE user_cursor;
    DEALLOCATE user_cursor;

    SELECT * FROM @result;
END;
GO

-- Admin sends the same message to every other user
CREATE PROCEDURE sp_Cursor_BroadcastMessage
    @admin_id INT,
    @message  VARCHAR(8000)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE User_id = @admin_id AND role = 'Admin')
    BEGIN
        PRINT 'Only admin can broadcast';
        RETURN;
    END

    IF @message IS NULL OR LEN(LTRIM(RTRIM(@message))) = 0
    BEGIN
        PRINT 'Message cannot be empty';
        RETURN;
    END

    DECLARE @uid INT;

    DECLARE msg_cursor CURSOR FOR
        SELECT User_id FROM Users WHERE User_id <> @admin_id;

    OPEN msg_cursor;
    FETCH NEXT FROM msg_cursor INTO @uid;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO Message (sender_id, receiver_id, message_text)
        VALUES (@admin_id, @uid, @message);

        FETCH NEXT FROM msg_cursor INTO @uid;
    END

    CLOSE msg_cursor;
    DEALLOCATE msg_cursor;

    PRINT 'Broadcast sent to all users';
END;
GO

-- Count members of every group
CREATE PROCEDURE sp_Cursor_GroupMemberCount
AS
BEGIN
    DECLARE @gid INT, @gname VARCHAR(100), @cnt INT;
    DECLARE @result TABLE (group_id INT, group_name VARCHAR(100), total_members INT);

    DECLARE grp_cursor CURSOR FOR
        SELECT group_id, group_name FROM Groups;

    OPEN grp_cursor;
    FETCH NEXT FROM grp_cursor INTO @gid, @gname;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @cnt = COUNT(*) FROM Group_Member WHERE group_id = @gid;

        INSERT INTO @result VALUES (@gid, @gname, @cnt);

        FETCH NEXT FROM grp_cursor INTO @gid, @gname;
    END

    CLOSE grp_cursor;
    DEALLOCATE grp_cursor;

    SELECT * FROM @result;
END;
GO

/* ============================================================
   8. CHECK QUERIES (they only read data)
   Select ONE query and press F5 to run it.
   ============================================================ */

-- 1. All users
SELECT * FROM Users;

-- 2. Online users only
SELECT * FROM vw_OnlineUsers;

-- 3. Dropdown list for the Send Message form (hides user 1)
EXEC sp_GetUsers @exclude_id = 1;

-- 4. Search users (by name, email or phone)
EXEC sp_SearchUsers 'sara';
EXEC sp_SearchUsers '0300';

-- 5. All private messages with sender and receiver names
SELECT * FROM vw_MessageDetails ORDER BY send_time;

-- 6. Chat between two users (Ali = 1, Sara = 2)
EXEC sp_GetChatHistory 1, 2;

-- 7. Unread messages for each user (function)
SELECT User_id, full_name, dbo.fn_GetUnreadCount(User_id) AS unread_messages
FROM Users;

-- 8. Messages sent by each user (function)
SELECT User_id, full_name, dbo.fn_GetMessageCount(User_id) AS messages_sent
FROM Users;

-- 9. Deleted (hidden) messages
SELECT * FROM Message WHERE is_deleted = 1;

-- 10. All groups with creator name
SELECT g.group_id, g.group_name, g.description, u.full_name AS created_by
FROM Groups g
JOIN Users u ON u.User_id = g.created_by;

-- 11. Members of every group
SELECT * FROM vw_GroupMembers ORDER BY group_name;

-- 12. Groups of one user (function returning a table)
SELECT * FROM dbo.fn_GetUserGroups(2);

-- 13. Members count of each group (function)
SELECT group_id, group_name, dbo.fn_GetGroupMemberCount(group_id) AS total_members
FROM Groups;

-- 14. Messages of group 1
EXEC sp_GetGroupMessages 1;
SELECT * FROM vw_GroupMessageDetails;

-- 15. Login sessions with names (NULL logout = still logged in)
SELECT u.full_name, ls.login_time, ls.logout_time
FROM Login_Session ls
JOIN Users u ON u.User_id = ls.User_id
ORDER BY ls.login_time;

-- 16. Users who are currently logged in
SELECT DISTINCT u.full_name
FROM Login_Session ls
JOIN Users u ON u.User_id = ls.User_id
WHERE ls.logout_time IS NULL;

-- 17. Reports with names
SELECT * FROM vw_ReportDetails;

-- 18. Audit log (filled by the audit triggers)
SELECT * FROM User_Audit ORDER BY action_time DESC;

-- 19. Users as Available / Not Available (cursor)
EXEC sp_Cursor_UserStatusList;

-- 20. Members of every group (cursor)
EXEC sp_Cursor_GroupMemberCount;

-- 21. Row count of every table
SELECT 'Users' AS table_name, COUNT(*) AS total FROM Users
UNION ALL SELECT 'Login_Session', COUNT(*) FROM Login_Session
UNION ALL SELECT 'Groups',        COUNT(*) FROM Groups
UNION ALL SELECT 'Group_Member',  COUNT(*) FROM Group_Member
UNION ALL SELECT 'Group_Message', COUNT(*) FROM Group_Message
UNION ALL SELECT 'Message',       COUNT(*) FROM Message
UNION ALL SELECT 'Report',        COUNT(*) FROM Report
UNION ALL SELECT 'User_Audit',    COUNT(*) FROM User_Audit;

-- 22. List all triggers, procedures, functions and views
SELECT name AS trigger_name, OBJECT_NAME(parent_id) AS on_table FROM sys.triggers;
SELECT name FROM sys.procedures ORDER BY name;
SELECT name, type_desc FROM sys.objects WHERE type IN ('FN', 'IF', 'TF') ORDER BY name;
SELECT name FROM sys.views ORDER BY name;
GO

/* ============================================================
   9. TRIGGER AND PROCEDURE TESTS
   Each block ends with ROLLBACK, so your real data is NOT changed.
   Select ONE block and press F5.
   ============================================================ */

-- ---- TRIGGER 1: trg_User_Insert_Audit ----
BEGIN TRAN;
    EXEC sp_RegisterUser 'test_user', 'test@123', 'Test User', 'test@gmail.com', '03099999999';
    SELECT * FROM User_Audit WHERE user_name = 'test_user';   -- expect action = INSERT
ROLLBACK;
GO

-- ---- TRIGGER 2: trg_User_Delete_Audit ----
BEGIN TRAN;
    EXEC sp_RegisterUser 'test_user', 'test@123', 'Test User', 'test@gmail.com', '03099999999';

    DECLARE @id INT;
    SELECT @id = User_id FROM Users WHERE User_name = 'test_user';
    EXEC sp_DeleteUser @id;

    SELECT * FROM User_Audit WHERE user_name = 'test_user';   -- expect INSERT and DELETE
ROLLBACK;
GO

-- ---- TRIGGER 3: trg_Login_SetOnline ----
BEGIN TRAN;
    SELECT User_name, status FROM Users WHERE User_id = 3;    -- before: offline
    EXEC sp_UserLogin 'umer_user', 'umer@123';
    SELECT User_name, status FROM Users WHERE User_id = 3;    -- after: online
ROLLBACK;
GO

-- ---- TRIGGER 4: trg_Logout_SetOffline ----
BEGIN TRAN;
    EXEC sp_UserLogin 'sara_user', 'sara@123';
    EXEC sp_UserLogout 2;
    SELECT User_name, status FROM Users WHERE User_id = 2;    -- expect: offline
ROLLBACK;
GO

-- ---- TRIGGER 5: trg_Message_SoftDelete ----
BEGIN TRAN;
    DELETE FROM Message WHERE message_id = 3;
    SELECT message_id, message_text, is_deleted
    FROM Message WHERE message_id = 3;                        -- row still exists, is_deleted = 1
ROLLBACK;
GO

-- ---- TRIGGER 6: trg_Group_AddCreator ----
BEGIN TRAN;
    EXEC sp_CreateGroup 'Test Group', 'Trigger test', 3;
    SELECT g.group_name, u.full_name, gm.member_role
    FROM Group_Member gm
    JOIN Groups g ON g.group_id = gm.group_id
    JOIN Users u  ON u.User_id  = gm.User_id
    WHERE g.group_name = 'Test Group';                        -- expect Umer as admin
ROLLBACK;
GO

-- ---- PROCEDURE TESTS ----

-- Send a message, then read it back
BEGIN TRAN;
    EXEC sp_SendMessage 2, 4, 'Test message';
    EXEC sp_GetChatHistory 2, 4;
ROLLBACK;
GO

-- Mark messages as read
BEGIN TRAN;
    EXEC sp_MarkMessagesRead 2, 4;
    SELECT message_id, message_text, status FROM Message WHERE sender_id = 4 AND receiver_id = 2;
ROLLBACK;
GO

-- Unsend last message
BEGIN TRAN;
    EXEC sp_SendMessage 2, 4, 'This will be unsent';
    EXEC sp_UnsendMessage 2, 4;
    EXEC sp_GetChatHistory 2, 4;                              -- the new message should not show
ROLLBACK;
GO

-- Broadcast message from admin
BEGIN TRAN;
    EXEC sp_Cursor_BroadcastMessage 1, 'Meeting at 5pm';
    SELECT receiver_id, message_text FROM Message WHERE message_text = 'Meeting at 5pm';
ROLLBACK;
GO

-- Group message (member vs non-member)
BEGIN TRAN;
    EXEC sp_SendGroupMessage 1, 2, 'Hello group';             -- Sara is a member: works
    EXEC sp_SendGroupMessage 1, 5, 'I am not a member';       -- Bilal is not: error message
    EXEC sp_GetGroupMessages 1;
ROLLBACK;
GO

-- Create reports (with the report text)
BEGIN TRAN;
    EXEC sp_CreateReport 1, 'User Report', 3, NULL, NULL, NULL, 'Spam messages';
    EXEC sp_CreateReport 1, 'Message Report', NULL, 1, NULL, NULL, 'Bad language';
    SELECT TOP 2 * FROM Report ORDER BY report_id DESC;
ROLLBACK;
GO

-- Change a user's role (only admin can do it)
BEGIN TRAN;
    EXEC sp_ChangeUserRole 1, 4, 'Admin';                     -- Ali makes Ayesha admin
    SELECT User_name, role FROM Users WHERE User_id = 4;
ROLLBACK;
GO

/*
   To really make a user admin, run this WITHOUT the rollback:
   EXEC sp_ChangeUserRole 1, 4, 'Admin';

   NOTE: Passwords are stored as plain text to match the sample data.
   In a real application, store hashed passwords instead.
*/
