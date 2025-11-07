// /////////////////////////////////////////////// PARENT CLASS -> BANK ACCOUNT ///////////////////////////////////////////////
abstract class BankAccount {
  // Properties
  final int accountNumber;
  String accountHolder;
  double balance;
  List<String> transactions = [];

  BankAccount({
    required this.accountNumber,
    required this.accountHolder,
    required this.balance,
  });

  // Display account information
  void displayInfo() {
    print('Account Number: $accountNumber');
    print('Holder: $accountHolder');
    print('Balance: \$${balance.toStringAsFixed(2)}');
    print('Transaction History:');
    if (transactions.isEmpty) {
      print('  No transactions yet.');
    } else {
      for (var t in transactions) {
        print('  - $t');
      }
    }
  }

  // Record transaction (internal use)
  void recordTransaction(String description) {
    transactions.add(description);
  }

  // Abstract methods to be implemented by subclasses
  void deposit(double amount);
  void withdraw(double amount);
}

// /////////////////////////////////////////////// INTERFACE -> INTEREST BEARING ///////////////////////////////////////////////
abstract class InterestBearing {
  void calculateInterest();
}

// /////////////////////////////////////////////// CHILD CLASS -> SAVINGS ACCOUNT ///////////////////////////////////////////////
class SavingsAccount extends BankAccount implements InterestBearing {
  static const double minBalance = 500;
  static const double interestRate = 0.02;
  int withdrawals = 0;

  SavingsAccount({
    required int accNo,
    required String holder,
    required double balance,
  }) : super(accountNumber: accNo, accountHolder: holder, balance: balance);

  @override
  void deposit(double amount) {
    balance += amount;
    recordTransaction('Deposited \$${amount.toStringAsFixed(2)}');
    print('Deposited \$${amount.toStringAsFixed(2)}');
  }

  @override
  void withdraw(double amount) {
    if (withdrawals >= 3) {
      print('Withdrawal limit reached.');
      return;
    }
    if (balance - amount < minBalance) {
      print('Cannot go below minimum balance.');
      return;
    }
    balance -= amount;
    withdrawals++;
    recordTransaction('Withdrew \$${amount.toStringAsFixed(2)}');
    print('Withdrew \$${amount.toStringAsFixed(2)}');
  }

  @override
  void calculateInterest() {
    double interest = balance * interestRate;
    balance += interest;
    recordTransaction('Interest added: \$${interest.toStringAsFixed(2)}');
    print('Interest added: \$${interest.toStringAsFixed(2)}');
  }
}

// /////////////////////////////////////////////// CHILD CLASS -> CHECKING ACCOUNT ///////////////////////////////////////////////
class CheckingAccount extends BankAccount {
  CheckingAccount({
    required int accNo,
    required String holder,
    required double balance,
  }) : super(accountNumber: accNo, accountHolder: holder, balance: balance);

  @override
  void deposit(double amount) {
    balance += amount;
    recordTransaction('Deposited \$${amount.toStringAsFixed(2)}');
    print('Deposited \$${amount.toStringAsFixed(2)}');
  }

  @override
  void withdraw(double amount) {
    if (balance - amount < 0) {
      balance -= 35; // overdraft fee
      recordTransaction('Overdraft! \$35 fee charged.');
      print('Overdraft! \$35 fee charged.');
    } else {
      balance -= amount;
      recordTransaction('Withdrew \$${amount.toStringAsFixed(2)}');
      print('Withdrew \$${amount.toStringAsFixed(2)}');
    }
  }
}

// /////////////////////////////////////////////// CHILD CLASS -> PREMIUM ACCOUNT ///////////////////////////////////////////////
class PremiumAccount extends BankAccount implements InterestBearing {
  static const double minBalance = 10000;
  static const double interestRate = 0.05;

  PremiumAccount({
    required int accNo,
    required String holder,
    required double balance,
  }) : super(accountNumber: accNo, accountHolder: holder, balance: balance);

  @override
  void deposit(double amount) {
    balance += amount;
    recordTransaction('Deposited \$${amount.toStringAsFixed(2)}');
    print('Deposited \$${amount.toStringAsFixed(2)}');
  }

  @override
  void withdraw(double amount) {
    if (balance - amount < minBalance) {
      print('Cannot go below minimum balance.');
      return;
    }
    balance -= amount;
    recordTransaction('Withdrew \$${amount.toStringAsFixed(2)}');
    print('Withdrew \$${amount.toStringAsFixed(2)}');
  }

  @override
  void calculateInterest() {
    double interest = balance * interestRate;
    balance += interest;
    recordTransaction('Interest added: \$${interest.toStringAsFixed(2)}');
    print('Interest added: \$${interest.toStringAsFixed(2)}');
  }
}

// /////////////////////////////////////////////// CHILD CLASS -> STUDENT ACCOUNT ///////////////////////////////////////////////
class StudentAccount extends BankAccount {
  static const double maxBalance = 5000;

  StudentAccount({
    required int accNo,
    required String holder,
    required double balance,
  }) : super(accountNumber: accNo, accountHolder: holder, balance: balance);

  @override
  void deposit(double amount) {
    if (balance + amount > maxBalance) {
      print('Cannot exceed max balance of \$${maxBalance.toStringAsFixed(2)}');
      return;
    }
    balance += amount;
    recordTransaction('Deposited \$${amount.toStringAsFixed(2)}');
    print('Deposited \$${amount.toStringAsFixed(2)}');
  }

  @override
  void withdraw(double amount) {
    if (balance - amount < 0) {
      print('Insufficient funds.');
      return;
    }
    balance -= amount;
    recordTransaction('Withdrew \$${amount.toStringAsFixed(2)}');
    print('Withdrew \$${amount.toStringAsFixed(2)}');
  }
}

// /////////////////////////////////////////////// BANK CLASS ///////////////////////////////////////////////
class Bank {
  List<BankAccount> accounts = [];

  void createAccount(BankAccount account) {
    accounts.add(account);
  }

  BankAccount? findAccount(int accNo) {
    try {
      return accounts.firstWhere((a) => a.accountNumber == accNo);
    } catch (_) {
      print('Error: Account $accNo not found.');
      return null;
    }
  }

  void transfer(int from, int to, double amount) {
    var sender = findAccount(from);
    var receiver = findAccount(to);
    if (sender == null || receiver == null) return;

    sender.withdraw(amount);
    receiver.deposit(amount);

    sender.recordTransaction(
        'Transferred \$${amount.toStringAsFixed(2)} to account ${receiver.accountNumber}');
    receiver.recordTransaction(
        'Received \$${amount.toStringAsFixed(2)} from account ${sender.accountNumber}');
    print(
        'Transferred \$${amount.toStringAsFixed(2)} from ${sender.accountHolder} to ${receiver.accountHolder}');
  }

  void applyMonthlyInterest() {
    for (var acc in accounts.whereType<InterestBearing>()) {
      acc.calculateInterest();
    }
  }

  void generateReport() {
    print('\n========== BANK REPORT ==========\n');
    for (var acc in accounts) {
      acc.displayInfo();
      print('------------------');
    }
  }
}

// /////////////////////////////////////////////// MAIN FUNCTION ///////////////////////////////////////////////
void main() {
  Bank bank = Bank();

  // Create accounts
  var savings = SavingsAccount(accNo: 1001, holder: "Alice", balance: 1000);
  var checking = CheckingAccount(accNo: 1002, holder: "Bob", balance: 200);
  var premium = PremiumAccount(accNo: 1003, holder: "Charlie", balance: 15000);
  var student = StudentAccount(accNo: 1004, holder: "Daisy", balance: 1000);

  bank.createAccount(savings);
  bank.createAccount(checking);
  bank.createAccount(premium);
  bank.createAccount(student);

  // Operations
  savings.deposit(200);
  savings.withdraw(100);
  savings.calculateInterest();

  checking.withdraw(250);
  premium.calculateInterest();
  student.deposit(300);
  student.withdraw(150);

  // Transfer
  bank.transfer(1003, 1002, 500);

  // Apply monthly interest
  bank.applyMonthlyInterest();

  // Generate report
  bank.generateReport();
}
