package com.joysistvi.clothingretailapp.view;

import com.joysistvi.clothingretailapp.model.User;
import com.joysistvi.clothingretailapp.service.UserService;

import java.util.List;
import java.util.Scanner;
import static com.joysistvi.clothingretailapp.view.ConsoleOutput.truncate;

public class UserView {

    private final UserService userService;
    private final Scanner scanner;
    private final ConsoleInput input;

    // Initializes UserView with its required dependencies.
    public UserView(UserService userService, Scanner scanner) {
        this.userService = userService;
        this.scanner = scanner;
        this.input = new ConsoleInput(scanner);
    }

    // Displays and handles the user menu.
    public void handleMenu() {
        while (true) {
            ConsoleOutput.clearScreen();
            System.out.println("\n=== MANAGE CASHIER ACCOUNTS ===");
            System.out.println("1. View Active Cashiers");
            System.out.println("2. Register Cashier Account");
            System.out.println("3. Update Cashier Account");
            System.out.println("4. Search Cashier Account");
            System.out.println("5. Archive Cashier Account");
            System.out.println("6. Restore Cashier Account");
            System.out.println("7. View Archived Cashiers");
            System.out.println("0. Back");

            ConsoleOutput.inputDivider();
            Integer choice = input.integerOrNull("Choose an option: ");
            if (choice == null) {
                return;
            }

            switch (choice) {
                case 1 -> displayAllUsers();
                case 2 -> promptCreateUser();
                case 3 -> promptUpdateUser();
                case 4 -> promptSearchUsers();
                case 5 -> promptArchiveUser();
                case 6 -> promptRestoreUser();
                case 7 -> displayAllUsers(true);
                case 0 -> {
                    return;
                }
                default -> System.out.println("Invalid option. Please try again.");
            }
            if (!ConsoleOutput.pause(scanner)) return;
        }
    }

    // Displays all users records.
    public void displayAllUsers() {
        displayAllUsers(false);
    }

    // Displays all users records.
    public void displayAllUsers(boolean isArchived) {
        ConsoleOutput.operationHeader(isArchived ? "VIEW ARCHIVED CASHIERS" : "VIEW ACTIVE CASHIERS");
        List<User> users = isArchived ? userService.getAllArchivedUsers() : userService.getAllActiveUsers();

        String title = isArchived ? "Archived Cashiers" : "Active Cashiers";
        printUsers(users, title);
    }


    // Prompts the user to create user.
    public void promptCreateUser() {
        ConsoleOutput.operationHeader("REGISTER CASHIER ACCOUNT");

        ConsoleOutput.inputDivider();
        String username = input.requiredOrNull("Enter username: ");
        if (username == null) {
            return;
        }

        String password = input.requiredOrNull("Enter password: ");
        if (password == null) {
            return;
        }

        String fullName = input.requiredOrNull("Enter full name: ");
        if (fullName == null) {
            return;
        }

        String role = "USER";

        boolean created = userService.createUser(
                username, password, fullName, role
        );

        if (created) {
            System.out.println(
                    "\nUser '" + username.trim() +
                            "' created successfully!"
            );
        } else {
            System.out.println("\nFailed to create user.");
        }
    }


    // Prompts the user to update user.
    public void promptUpdateUser() {
        ConsoleOutput.operationHeader("UPDATE CASHIER ACCOUNT");
        ConsoleOutput.inputDivider();
        Integer id = input.positiveOrNull("Enter user id: ");
        if (id == null) return;

        User existing = userService.findById(id);
        if (existing == null) {
            System.out.println("\nNo user found with ID " + id + ".");
            return;
        }
        if (!"USER".equals(existing.getRole())) {
            System.out.println("Validation Error: Only cashier accounts can be managed here.");
            return;
        }
        System.out.println("Current: " + existing.getUsername() + " | " + existing.getFull_name());
        System.out.println("1. Username");
        System.out.println("2. Full Name");
        System.out.println("0. Cancel");
        ConsoleOutput.inputDivider();
        Integer choice = input.integerOrNull("Which detail to change? ");
        if (choice == null || choice == 0) return;
        String username = existing.getUsername();
        String fullName = existing.getFull_name();
        switch (choice) {
            case 1 -> { username = input.requiredOrNull("Enter new username: "); if (username == null) return; }
            case 2 -> { fullName = input.requiredOrNull("Enter new full name: "); if (fullName == null) return; }
            default -> { System.out.println("Invalid option."); return; }
        }
        boolean updated = userService.updateUser(id, username, fullName);
        System.out.println(updated ? "\nUser updated successfully!" : "\nFailed to update user.");
    }


    // Prompts the user to archive user.
    public void promptArchiveUser() {
        ConsoleOutput.operationHeader("ARCHIVE CASHIER ACCOUNT");
        ConsoleOutput.inputDivider();
        Integer id = input.positiveOrNull("Enter user id: ");
        if (id == null) {
            return;
        }

        if (!isCashierAccount(id)) return;
        boolean archived = userService.archiveUser(id);

        if (archived) {
            System.out.println("\nUser ID " + id + " archived successfully!");
        } else {
            System.out.println("\nNo user found with ID " + id + ".");
        }
    }

    // Prompts the user to restore user.
    public void promptRestoreUser() {
        ConsoleOutput.operationHeader("RESTORE CASHIER ACCOUNT");
        List<User> users = userService.getAllArchivedUsers();
        printUsers(users, "Archived Cashiers");

        if (users == null || users.stream().noneMatch(user -> "USER".equals(user.getRole()))) {
            return;
        }

        ConsoleOutput.inputDivider();
        Integer id = input.positiveOrNull("Enter user id: ");
        if (id == null) {
            return;
        }

        if (!isCashierAccount(id)) return;
        boolean restored = userService.restoreUser(id);

        if (restored) {
            System.out.println("\nUser ID " + id + " restored successfully!");
        } else {
            System.out.println("\nNo user found with ID " + id + ".");
        }
    }

    // Prompts the user to search users.
    public void promptSearchUsers() {
        ConsoleOutput.operationHeader("SEARCH CASHIER ACCOUNTS");
        ConsoleOutput.inputDivider();
        String keyword = input.requiredOrNull("Enter keyword (search): ");
        if (keyword == null) {
            return;
        }

        List<User> users = userService.searchUsers(keyword);
        printUsers(users, "Search Users");
    }


    // Prevents account management operations from affecting an Admin account.
    private boolean isCashierAccount(int id) {
        User user = userService.findById(id);
        if (user == null) {
            System.out.println("Validation Error: Account was not found.");
            return false;
        }
        if (!"USER".equals(user.getRole())) {
            System.out.println("Validation Error: Only cashier accounts can be managed here.");
            return false;
        }
        return true;
    }

    // Prints only Cashier accounts in the Admin's account management screen.
    private void printUsers(List<User> users, String title) {
        System.out.println("\n----- " + title + " -----");
        System.out.printf("%-4s| %-20s| %-28s%n", "ID", "Username", "Full Name");

        List<User> cashiers = users == null ? List.of() : users.stream()
                .filter(user -> "USER".equals(user.getRole())).toList();
        if (cashiers.isEmpty()) {
            System.out.println("No cashier accounts found.");
            return;
        }

        for (User user : cashiers) {
            System.out.printf("%-4d| %-20s| %-28s%n",
                    user.getId(),
                    truncate(user.getUsername(), 20),
                    truncate(user.getFull_name(), 28));
        }
    }
}
