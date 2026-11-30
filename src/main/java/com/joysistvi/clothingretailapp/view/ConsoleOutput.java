package com.joysistvi.clothingretailapp.view;

public final class ConsoleOutput {
    private static final String INPUT_BORDER = "------------------------------------------------------------";

    private ConsoleOutput() {}

    // Clears the console in terminals with ANSI support
    public static void clearScreen() {
        System.out.print("\033[H\033[2J");
        System.out.flush();
    }

    // Separates reference data and menu options from the next input prompt.
    public static void inputDivider() {
        System.out.println("\n" + INPUT_BORDER);
    }

    // Clears the previous screen and identifies the operation being performed.
    public static void operationHeader(String title) {
        clearScreen();
        System.out.println("\n===== " + title + " =====");
    }

    // Keep operation results visible before the next screen is cleared
    public static boolean pause(java.util.Scanner scanner) {
        System.out.print("\nPress Enter to continue...");
        try {
            scanner.nextLine();
            return true;
        } catch (java.util.NoSuchElementException | IllegalStateException e) {
            return false;
        }
    }

    // Formats Philippine peso amounts consistently on receipts.
    public static String formatCurrency(java.math.BigDecimal amount) {
        return "PHP " + String.format(java.util.Locale.US, "%,.2f", amount);
    }

    // Shorten long strings only for display
    public static String truncate(String text, int maxLength) {
        if (text == null) return "";
        if (text.length() <= maxLength) return text;
        if (maxLength <= 3) return text.substring(0, maxLength);
        return text.substring(0, maxLength - 3) + "...";
    }
}
