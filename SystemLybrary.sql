-- Final Assignment - Database System == ELIAS ALBERTO LAQUIMANE

-- I used the Documentation: MariaDB Server Knowledge Base to wrie the assignment 

-- Create the database for the SystemLibrary.
CREATE DATABASE IF NOT EXISTS SystemLibrary;
USE SystemLibrary;

-- Publishers - who actually publishes the books.
-- keep the name must be unique, address, and website.
CREATE TABLE publishers (
  publisher_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  address TEXT,
  website VARCHAR(255),
  UNIQUE(name)
);

-- Authors - split into given and family name for flexibility.
CREATE TABLE authors (
  author_id INT AUTO_INCREMENT PRIMARY KEY,
  given_name VARCHAR(100) NOT NULL,
  family_name VARCHAR(100) NOT NULL,
  biography TEXT,
  UNIQUE (given_name, family_name)
);

-- Categories help group books by genre or subject.
CREATE TABLE categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
);

-- Main table - the books themselves.
-- Linked to a publisher, may have an ISBN, year, language, and summary.
CREATE TABLE books (
  book_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(500) NOT NULL,
  isbn VARCHAR(20) UNIQUE,
  publisher_id INT,
  publication_year YEAR,
  pages INT,
  language VARCHAR(50),
  summary TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
    ON DELETE SET NULL -- If the publisher is deleted, the book stays, just without a publisher.
);

-- Many-to-many link between books and authors.
-- A book can have multiple authors, and authors can write multiple books.
CREATE TABLE book_authors (
  book_id INT NOT NULL,
  author_id INT NOT NULL,
  role VARCHAR(100) DEFAULT 'Author', 
  PRIMARY KEY (book_id, author_id),
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
  FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
);

-- Many-to-many link between books and categories.
CREATE TABLE book_categories (
  book_id INT NOT NULL,
  category_id INT NOT NULL,
  PRIMARY KEY (book_id, category_id),
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
  FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
);

-- Library branches useful - if the library has more than one location.
CREATE TABLE branches (
  branch_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL UNIQUE,
  address TEXT,
  phone VARCHAR(50)
);

-- Physical copies of books.
-- A single title can exist in multiple branches, in different conditions and states.
CREATE TABLE copies (
  copy_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  book_id INT NOT NULL,
  branch_id INT NOT NULL,
  accession_no VARCHAR(100) NOT NULL,            
  copy_condition ENUM('new','good','used','damaged') DEFAULT 'good',
  status ENUM('available','on_loan','reserved','lost','maintenance') DEFAULT 'available',
  added_date DATE DEFAULT CURRENT_DATE,         
  UNIQUE (accession_no),
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id) ON DELETE CASCADE,
  INDEX (book_id),
  INDEX (branch_id),
  INDEX (status)
);


-- Patrons - library members who borrow books.
CREATE TABLE patrons (
  patron_id INT AUTO_INCREMENT PRIMARY KEY,
  card_no VARCHAR(50) NOT NULL UNIQUE, 
  given_name VARCHAR(100) NOT NULL,
  family_name VARCHAR(100) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(50),
  address TEXT,
  joined_date DATE DEFAULT (CURRENT_DATE),
  active BOOLEAN DEFAULT TRUE 
);

-- Staff - members who work in the library.
CREATE TABLE staff (
  staff_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(100) NOT NULL UNIQUE,
  full_name VARCHAR(200) NOT NULL,
  role VARCHAR(100), -
  email VARCHAR(255),
  hired_date DATE,
  active BOOLEAN DEFAULT TRUE
);

-- Loans - tracks book copy borrowings.
-- Stores loan dates, due dates, return dates, and who handled the transaction.
CREATE TABLE loans (
  loan_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  copy_id BIGINT NOT NULL,
  patron_id INT NOT NULL,
  staff_id INT NOT NULL, 
  loan_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  due_date DATE NOT NULL,
  return_date DATETIME DEFAULT NULL,
  status ENUM('borrowed','returned','overdue','lost') NOT NULL DEFAULT 'borrowed',
  notes TEXT,
  FOREIGN KEY (copy_id) REFERENCES copies(copy_id),
  FOREIGN KEY (patron_id) REFERENCES patrons(patron_id),
  FOREIGN KEY (staff_id) REFERENCES staff(staff_id),
  INDEX (patron_id),
  INDEX (copy_id),
  INDEX (status)
);

-- Reservations - when a patron requests a book that’s currently unavailable.
CREATE TABLE reservations (
  reservation_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  book_id INT NOT NULL,
  patron_id INT NOT NULL,
  reserved_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  expires_at DATETIME,
  status ENUM('active','fulfilled','cancelled','expired') DEFAULT 'active',
  notify_sent BOOLEAN DEFAULT FALSE, -- whether they’ve been notified via email/SMS
  FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
  FOREIGN KEY (patron_id) REFERENCES patrons(patron_id) ON DELETE CASCADE,
  INDEX (book_id),
  INDEX (patron_id),
  INDEX (status)
);

-- Fines - tied to loans (for late returns, damages, or lost books).
CREATE TABLE fines (
  fine_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  loan_id BIGINT NOT NULL,
  amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0), -- can’t be negative
  paid BOOLEAN DEFAULT FALSE,
  issued_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  paid_at DATETIME DEFAULT NULL,
  reason VARCHAR(255),
  FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE CASCADE,
  INDEX (paid)
);

-- Audit logs - keeps track of key actions (what happened, who did it, and when).
CREATE TABLE audit_logs (
  log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  entity VARCHAR(100),
  entity_id VARCHAR(100),
  action VARCHAR(50),
  performed_by VARCHAR(100),
  performed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  details TEXT
);
