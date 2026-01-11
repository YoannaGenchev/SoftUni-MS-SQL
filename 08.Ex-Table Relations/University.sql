CREATE DATABASE [University];
GO
USE [University];
GO

CREATE TABLE [Majors] (
    [MajorID] INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    [Name]    NVARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE [Students] (
    [StudentID]      INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    [StudentNumber]  NVARCHAR(20) NOT NULL UNIQUE,
    [StudentName]    NVARCHAR(120) NOT NULL,
    [MajorID]        INT NOT NULL
        CONSTRAINT [FK_Students_Majors]
        FOREIGN KEY REFERENCES [Majors]([MajorID])
);
GO

CREATE TABLE [Subjects] (
    [SubjectID]   INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    [SubjectName] NVARCHAR(120) NOT NULL UNIQUE
);
GO


CREATE TABLE [Agenda] (
    [StudentID] INT NOT NULL,
    [SubjectID] INT NOT NULL,
    CONSTRAINT [PK_Agenda] PRIMARY KEY ([StudentID], [SubjectID]),
    CONSTRAINT [FK_Agenda_Students]
        FOREIGN KEY ([StudentID]) REFERENCES [Students]([StudentID]),
    CONSTRAINT [FK_Agenda_Subjects]
        FOREIGN KEY ([SubjectID]) REFERENCES [Subjects]([SubjectID])
);
GO

CREATE TABLE [Payments] (
    [PaymentID]     INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    [PaymentDate]   DATE NOT NULL,
    [PaymentAmount] DECIMAL(15,2) NOT NULL,
    [StudentID]     INT NOT NULL
        CONSTRAINT [FK_Payments_Students]
        FOREIGN KEY REFERENCES [Students]([StudentID])
);
GO
