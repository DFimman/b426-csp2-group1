package com.joysistvi.clothingretailapp.view;

import java.math.BigDecimal;
import java.util.NoSuchElementException;
import java.util.Scanner;

// Reads and validates console input. Business rules remain in the service layer.
public class ConsoleInput {
    private final Scanner scanner;

    public ConsoleInput(Scanner scanner) {
        this.scanner = scanner;
    }

    public ConsoleInput() {
        scanner = new Scanner(System.in);
    }

    // Optional fields may be blank. EOF is handled by the calling menu.
    public String text(String prompt) {
        System.out.print(prompt);
        return scanner.nextLine().trim();
    }

    // Required fields reject empty text; null on EOF lets legacy menus cancel cleanly.
    public String requiredOrNull(String prompt) {
        while (true) {
            String value;
            try {
                value = text(prompt);
            } catch (NoSuchElementException | IllegalStateException e) {
                System.out.println("\nInput Error: Unable to read input. Operation cancelled.");
                return null;
            }
            if (!value.isEmpty()) return value;
            System.out.println("\nValidation Error: Input cannot be blank. Try again.");
        }
    }

    // Use for operations where a nonblank string is required and EOF ends the menu.
    public String required(String prompt) {
        String value = requiredOrNull(prompt);
        if (value == null) throw new NoSuchElementException("Input closed");
        return value;
    }

    // Validates a whole-number selection, returning null on EOF.
    public Integer integerOrNull(String prompt) {
        while (true) {
            String raw = requiredOrNull(prompt);
            if (raw == null) return null;
            try {
                return Integer.parseInt(raw);
            } catch (NumberFormatException e) {
                System.out.println("\nInvalid input. Please try again. Enter a valid whole number.");
            }
        }
    }

    public int integer(String prompt) {
        Integer value = integerOrNull(prompt);
        if (value == null) throw new NoSuchElementException("Input closed");
        return value;
    }

    // Places a divider exactly once before a menu selection.
    public int menuChoice(String prompt) {
        ConsoleOutput.inputDivider();
        return integer(prompt);
    }

    public Integer positiveOrNull(String prompt) {
        while (true) {
            Integer value = integerOrNull(prompt);
            if (value == null) return null;
            if (value > 0) return value;
            System.out.println("\nInvalid input. Please try again. Enter a positive whole number.");
        }
    }

    public int positive(String prompt) {
        Integer value = positiveOrNull(prompt);
        if (value == null) throw new NoSuchElementException("Input closed");
        return value;
    }

    // Allows 0 for cancel/finish prompts, but never a negative ID.
    public int nonNegative(String prompt) {
        while (true) {
            int value = integer(prompt);
            if (value >= 0) return value;
            System.out.println("\nInvalid input. Please try again. Enter zero or a positive whole number.");
        }
    }

    // An empty optional field retains its current value during an update.
    public int optionalPositive(String prompt, int current) {
        return optionalInteger(prompt, current, 1);
    }

    public int optionalNonNegative(String prompt, int current) {
        return optionalInteger(prompt, current, 0);
    }

    private int optionalInteger(String prompt, int current, int minimum) {
        while (true) {
            String raw = text(prompt);
            if (raw.isEmpty()) return current;
            try {
                int value = Integer.parseInt(raw);
                if (value >= minimum) return value;
            } catch (NumberFormatException ignored) {
                // Invalid integers use the same retry path as out-of-range values.
            }
            System.out.println("\nInvalid input. Please try again. Enter a valid "
                    + (minimum == 0 ? "nonnegative" : "positive") + " whole number.");
        }
    }

    public double nonNegativeDouble(String prompt) {
        return readDouble(prompt, null);
    }

    public double optionalNonNegativeDouble(String prompt, double current) {
        return readDouble(prompt, current);
    }

    private double readDouble(String prompt, Double current) {
        while (true) {
            String raw = text(prompt);
            if (raw.isEmpty() && current != null) return current;
            try {
                double value = Double.parseDouble(raw);
                if (Double.isFinite(value) && value >= 0) return value;
            } catch (NumberFormatException ignored) {
                // Keep the user in the same field until a valid price is entered.
            }
            System.out.println("\nInvalid input. Please try again. Enter a valid nonnegative number.");
        }
    }

    // Validates the typed amount; checkout services still verify money and sufficient cash.
    public BigDecimal money(String prompt) {
        while (true) {
            String raw = required(prompt);
            try {
                BigDecimal value = new BigDecimal(raw);
                if (value.signum() >= 0) return value;
            } catch (NumberFormatException ignored) {
                // Invalid text is handled with the same message as negative cash.
            }
            System.out.println("\nInvalid input. Please try again. Enter a nonnegative money amount.");
        }
    }
}
