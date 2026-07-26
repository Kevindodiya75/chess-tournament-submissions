package com.example.demo.entity;

//import java.util.HashSet;
//import java.util.Set;
import jakarta.persistence.*;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;

@Entity
@Table(name = "player")
public class Player {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "player_id")
    private Long playerId;

    @NotBlank(message = "Player name is required")
    @Column(name = "player_name")
    private String playerName;

    @Min(value = 5, message = "Age should be greater than 5")
    private int age;

    private String gender;

    @Email(message = "Invalid email")
    @Column(unique = true)
    private String email;

    private String country;

    private int rating;

    // No Argument Constructor
    public Player() {
    }

    // All Argument Constructor
    public Player(Long playerId, String playerName, int age, String gender,
                  String email, String country, int rating) {
        this.playerId = playerId;
        this.playerName = playerName;
        this.age = age;
        this.gender = gender;
        this.email = email;
        this.country = country;
        this.rating = rating;
    }

    // Getters and Setters

    public Long getPlayerId() {
        return playerId;
    }

    public void setPlayerId(Long playerId) {
        this.playerId = playerId;
    }

    public String getPlayerName() {
        return playerName;
    }

    public void setPlayerName(String playerName) {
        this.playerName = playerName;
    }

    public int getAge() {
        return age;
    }

    public void setAge(int age) {
        this.age = age;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }
}