package com.joysistvi.clothingretailapp.view;

import com.joysistvi.clothingretailapp.model.SaleItem;
import java.util.List;

public class SaleItemView {
    // Displays receipt items in consistently aligned columns.
    public void display(List<SaleItem> items) {
        int lineWidth = "Line ID".length();
        int variantWidth = "Variant ID".length();
        int quantityWidth = "Qty".length();
        int priceWidth = "Unit Price".length();
        int subtotalWidth = "Subtotal".length();

        if (items != null) {
            for (SaleItem item : items) {
                lineWidth = Math.max(lineWidth, String.valueOf(item.getSaleItemId()).length());
                variantWidth = Math.max(variantWidth, String.valueOf(item.getVariantId()).length());
                quantityWidth = Math.max(quantityWidth, String.valueOf(item.getQuantity()).length());
                priceWidth = Math.max(priceWidth, ConsoleOutput.formatCurrency(item.getUnitPrice()).length());
                subtotalWidth = Math.max(subtotalWidth, ConsoleOutput.formatCurrency(item.getSubtotal()).length());
            }
        }

        String rowFormat = "%" + lineWidth + "s | %" + variantWidth + "s | %"
                + quantityWidth + "s | %" + priceWidth + "s | %" + subtotalWidth + "s%n";
        String divider = "-".repeat(lineWidth + variantWidth + quantityWidth + priceWidth + subtotalWidth + 12);

        System.out.printf(rowFormat, "Line ID", "Variant ID", "Qty", "Unit Price", "Subtotal");
        System.out.println(divider);
        if (items == null || items.isEmpty()) {
            System.out.println("No items found.");
        } else {
            for (SaleItem item : items) {
                System.out.printf(rowFormat, item.getSaleItemId(), item.getVariantId(), item.getQuantity(),
                        ConsoleOutput.formatCurrency(item.getUnitPrice()),
                        ConsoleOutput.formatCurrency(item.getSubtotal()));
            }
        }
        System.out.println(divider);
    }
}
