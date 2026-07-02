/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

import java.util.Date;

/**
 *
 * @author ASUS
 */
public class Product {

    private int productId;
    private String productName;
    private String description;
    private double price;
    private int stock;
    private String imageUrl;
    private int brandId;
    private int categoryId;
    private boolean status;
    private Date createdDate;
    private String brandName;
    private String categoryName;

    // ── Flash Drop fields ──
    private Date dropStartTime;   // null = sản phẩm bán bình thường
    private Integer dropQuantity; // null = không áp dụng drop, số lượng còn lại của đợt drop

    public Product() {
    }

    public Product(int productId, String productName, String description, double price, int stock,
            String imageUrl, int brandId, int categoryId, boolean status, Date createdDate) {
        this.productId = productId;
        this.productName = productName;
        this.description = description;
        this.price = price;
        this.stock = stock;
        this.imageUrl = imageUrl;
        this.brandId = brandId;
        this.categoryId = categoryId;
        this.status = status;
        this.createdDate = createdDate;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public int getStock() {
        return stock;
    }

    public void setStock(int stock) {
        this.stock = stock;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public int getBrandId() {
        return brandId;
    }

    public void setBrandId(int brandId) {
        this.brandId = brandId;
    }

    public int getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(int categoryId) {
        this.categoryId = categoryId;
    }

    public boolean isStatus() {
        return status;
    }

    public void setStatus(boolean status) {
        this.status = status;
    }

    public Date getCreatedDate() {
        return createdDate;
    }

    public void setCreatedDate(Date createdDate) {
        this.createdDate = createdDate;
    }

    public String getBrandName() {
        return brandName;
    }

    public void setBrandName(String brandName) {
        this.brandName = brandName;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public Date getDropStartTime() {
        return dropStartTime;
    }

    public void setDropStartTime(Date dropStartTime) {
        this.dropStartTime = dropStartTime;
    }

    public Integer getDropQuantity() {
        return dropQuantity;
    }

    public void setDropQuantity(Integer dropQuantity) {
        this.dropQuantity = dropQuantity;
    }

    // Sản phẩm có đang ở chế độ Flash Drop hay không (bất kể đã tới giờ hay chưa)
    public boolean isFlashDrop() {
        return dropStartTime != null;
    }

    // Đợt drop đã tới giờ mở bán hay chưa
    public boolean isDropLive() {
        return dropStartTime != null && new Date().after(dropStartTime);
    }

    // Đợt drop đã hết hàng giới hạn
    public boolean isDropSoldOut() {
        return dropQuantity != null && dropQuantity <= 0;
    }
}
