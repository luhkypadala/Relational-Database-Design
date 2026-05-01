--- Instructors ---

ALTER TABLE Instructors
ADD CONSTRAINT PK_Instructors
PRIMARY KEY (Instructor_ID);

--- Meeting 1 ---

ALTER TABLE Meeting
ADD CONSTRAINT PK_Meeting
PRIMARY KEY (Meeting_ID);

--- Degree_Program ---

ALTER TABLE Degree_Program
ADD CONSTRAINT PK_Degree_Program
PRIMARY KEY (Program_ID);

--- Course ---

ALTER TABLE Course
ADD CONSTRAINT PK_Course
PRIMARY KEY (Course_ID);

--- Course_Information ---

ALTER TABLE Course_Information
ADD CONSTRAINT PK_Course_Information
PRIMARY KEY (CRN, Year, Term);

ALTER TABLE Course_Information
ADD CONSTRAINT FK_Course_Information_Course
FOREIGN KEY (Course_ID)
REFERENCES Course(Course_ID);

ALTER TABLE Course_Information
ADD CONSTRAINT FK_Course_Information_Instructor
FOREIGN KEY (Instructor_ID)
REFERENCES Instructors(Instructor_ID);

--- Course_Requirement ---
ALTER TABLE Course_Requirement
ADD CONSTRAINT PK_Course_Requirement
PRIMARY KEY (Requirement_ID);

ALTER TABLE Course_Requirement
ADD CONSTRAINT FK_Course_Requirement_Program
FOREIGN KEY (Program_ID)
REFERENCES Degree_Program(Program_ID);

ALTER TABLE Course_Requirement
ADD CONSTRAINT FK_Course_Requirement_Course
FOREIGN KEY (Course_ID)
REFERENCES Course(Course_ID);

--- Meeting 2 ---

ALTER TABLE Meeting
ADD CONSTRAINT FK_Meeting_CRN_Year_Term
FOREIGN KEY (CRN, Year, Term)
REFERENCES Course_Information(CRN, Year, Term);

--- TA ---
ALTER TABLE TA
ADD CONSTRAINT PK_TA
PRIMARY KEY (TA_ID);

--- Class_TA ---
ALTER TABLE Class_TA
ADD CONSTRAINT PK_Class_TA
PRIMARY KEY (TA_ID, CRN, Year, Term);

ALTER TABLE Class_TA
ADD CONSTRAINT FK_Class_TA_CRN_Year_Term
FOREIGN KEY (CRN, Year, Term)
REFERENCES Course_Information(CRN, Year, Term);

ALTER TABLE Class_TA
ADD CONSTRAINT FK_Class_TA_TA_ID
FOREIGN KEY (TA_ID)
REFERENCES TA(TA_ID);