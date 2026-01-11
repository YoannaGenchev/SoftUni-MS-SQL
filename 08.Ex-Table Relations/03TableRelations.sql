--01
CREATE TABLE [Passports] (
    [PassportID] INT NOT NULL PRIMARY KEY,
    [PassportNumber] VARCHAR(20) NOT NULL
);
GO

CREATE TABLE [Persons] (
    [PersonID] INT NOT NULL,
    [FirstName] NVARCHAR(50) NOT NULL,
    [Salary] DECIMAL(15,2) NOT NULL,
    [PassportID] INT UNIQUE NOT NULL
);
GO

ALTER TABLE [Persons]
ADD CONSTRAINT PK_Persons PRIMARY KEY ([PersonID]);
GO

ALTER TABLE [Persons]
ADD CONSTRAINT FK_Persons_Passports
FOREIGN KEY ([PassportID]) REFERENCES [Passports]([PassportID]);
GO

INSERT INTO [Passports] ([PassportID], [PassportNumber])
VALUES 
(101, 'N34FG21B'),
(102, 'K65LO4R7'),
(103, 'ZE657QP2');
GO

INSERT INTO [Persons] ([PersonID], [FirstName], [Salary], [PassportID])
VALUES
(1, 'Roberto', 43300.00, 101),
(2, 'Tom',     56100.00, 102),
(3, 'Yana',    60200.00, 103);
GO

--02

CREATE TABLE [Manufacturers] (
    [ManufacturerID] INT NOT NULL PRIMARY KEY,
    [Name]           NVARCHAR(100) NOT NULL,
    [EstablishedOn]  DATE NULL
);
GO

CREATE TABLE [Models] (
    [ModelID]        INT NOT NULL PRIMARY KEY,
    [Name]           NVARCHAR(100) NOT NULL,
    [ManufacturerID] INT NOT NULL,
    CONSTRAINT [FK_Models_Manufacturers]
        FOREIGN KEY ([ManufacturerID]) 
        REFERENCES [Manufacturers]([ManufacturerID])
);
GO

INSERT INTO [Manufacturers] ([ManufacturerID], [Name], [EstablishedOn]) VALUES
(1, 'BMW',   '1916-03-07'),
(2, 'Tesla', '2003-01-01'),
(3, 'Lada',  '1966-05-01');
GO

INSERT INTO [Models] ([ModelID], [Name], [ManufacturerID]) VALUES
(101, 'X1',       1),
(102, 'i6',       1),
(103, 'Model S',  2),
(104, 'Model X',  2),
(105, 'Model 3',  2),
(106, 'Nova',     3);
GO

--03
CREATE TABLE [Students] (
    [StudentID] INT NOT NULL PRIMARY KEY,
    [Name]      NVARCHAR(100) NOT NULL
);
GO

CREATE TABLE [Exams] (
    [ExamID] INT NOT NULL PRIMARY KEY,
    [Name]   NVARCHAR(100) NOT NULL
);
GO

CREATE TABLE [StudentsExams] (
    [StudentID] INT NOT NULL,
    [ExamID]    INT NOT NULL,
    CONSTRAINT [PK_StudentsExams] PRIMARY KEY ([StudentID], [ExamID]),
    CONSTRAINT [FK_StudentsExams_Students]
        FOREIGN KEY ([StudentID]) REFERENCES [Students]([StudentID]),
    CONSTRAINT [FK_StudentsExams_Exams]
        FOREIGN KEY ([ExamID]) REFERENCES [Exams]([ExamID])
);
GO

INSERT INTO [Students] ([StudentID], [Name]) VALUES
(1, 'Mila'),
(2, 'Toni'),
(3, 'Ron');
GO

INSERT INTO [Exams] ([ExamID], [Name]) VALUES
(101, 'SpringMVC'),
(102, 'Neo4j'),
(103, 'Oracle 11g');
GO

INSERT INTO [StudentsExams] ([StudentID], [ExamID]) VALUES
(1, 101),
(1, 102),
(2, 101),
(2, 102),
(2, 103),
(3, 103);
GO

--04

CREATE TABLE [Teachers] (
    [TeacherID] INT NOT NULL PRIMARY KEY,
    [Name] NVARCHAR(100) NOT NULL,
    [ManagerID] INT NULL,
    CONSTRAINT [FK_Teachers_Manager]
        FOREIGN KEY ([ManagerID]) 
        REFERENCES [Teachers]([TeacherID])
);
GO

INSERT INTO [Teachers] ([TeacherID], [Name], [ManagerID]) VALUES
(101, 'John',  NULL),
(102, 'Maya',  106),
(103, 'Silvia',106),
(104, 'Ted',   105),
(105, 'Mark',  101),
(106, 'Greta', 101);
GO
