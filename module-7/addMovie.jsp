<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, beans.MoviesBean" %>
<%!
    // Makes typed text safe to display inside HTML
    private String escape(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;").replace("<", "&lt;")
                   .replace(">", "&gt;").replace("\"", "&quot;");
    }

    // Reads one form field and removes extra spaces
    private String field(HttpServletRequest req, String name) {
        String value = req.getParameter(name);
        return value == null ? "" : value.trim();
    }
%>
<%
    // Page: addMovie.jsp
    // Purpose: CREATE part of CRUD (Project Part 2). Collects a new movie in a
    // form, adds it using MoviesBean, then displays all records in a table.
    // Author: Megan Mosier

    request.setCharacterEncoding("UTF-8");

    MoviesBean bean = new MoviesBean();
    List<String[]> movies = null;       // all records for the table
    String errorMessage = null;         // holds an error to show the user

    // The form uses POST, so this block runs only when the form is submitted
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String title    = field(request, "title");
        String director = field(request, "director");
        String year     = field(request, "releaseYear");
        String genre    = field(request, "genre");
        String rating   = field(request, "rating");

        if (title.isEmpty() || director.isEmpty() || year.isEmpty()
                || genre.isEmpty() || rating.isEmpty()) {
            errorMessage = "Please fill in every field.";
        } else {
            try {
                int newId = bean.addMovie(title, director,
                        Integer.parseInt(year), genre, rating);
                // Reload the page so that Refresh does not add the movie twice
                response.sendRedirect("addMovie.jsp?added=" + newId);
                return;
            } catch (NumberFormatException e) {
                errorMessage = "Release Year must be a whole number.";
            } catch (Exception e) {
                errorMessage = "Database error: " + e.getMessage();
            }
        }
    }

    try {
        movies = bean.getAllMovies();
    } catch (Exception e) {
        errorMessage = "Database error: " + e.getMessage();
    }

    String added = request.getParameter("added");   // key of the new record
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add a Movie</title>
</head>
<body>
    <h1>Megan's Movies Database - Create</h1>
    <p>This page adds a record to the <b>meganmoviesdata</b> table in the CSD430
       database. Each record describes one movie: its ID, title, director,
       release year, genre, and rating. Fill in the form and click Add Movie.
       The Movie ID is assigned automatically.</p>

    <% if (errorMessage != null) { %>
        <p style="color:red;"><%= escape(errorMessage) %></p>
    <% } %>

    <% if (added != null) { %>
        <p style="color:green;">Movie added with Movie ID <%= escape(added) %>.</p>
    <% } %>

    <h2>New Movie</h2>
    <form method="post" action="addMovie.jsp">
        <p>
            <label for="title">Title:</label>
            <input type="text" name="title" id="title" maxlength="100" required>
        </p>
        <p>
            <label for="director">Director:</label>
            <input type="text" name="director" id="director" maxlength="60" required>
        </p>
        <p>
            <label for="releaseYear">Release Year:</label>
            <input type="number" name="releaseYear" id="releaseYear"
                   min="1888" max="2100" required>
        </p>
        <p>
            <label for="genre">Genre:</label>
            <input type="text" name="genre" id="genre" maxlength="30" required>
        </p>
        <p>
            <label for="rating">Rating:</label>
            <select name="rating" id="rating" required>
                <option value="">-- Select --</option>
                <option value="G">G</option>
                <option value="PG">PG</option>
                <option value="PG-13">PG-13</option>
                <option value="R">R</option>
                <option value="NC-17">NC-17</option>
                <option value="NR">NR</option>
            </select>
        </p>
        <input type="submit" value="Add Movie">
    </form>

    <h2>All Movie Records</h2>
    <% if (movies != null) { %>
        <table border="1" cellpadding="6">
            <thead>
                <tr>
                    <% for (String heading : MoviesBean.FIELD_TITLES) { %>
                        <th><%= heading %></th>
                    <% } %>
                </tr>
            </thead>
            <tbody>
                <% for (String[] movie : movies) { %>
                    <tr>
                        <% for (String value : movie) { %>
                            <td><%= escape(value) %></td>
                        <% } %>
                    </tr>
                <% } %>
            </tbody>
        </table>
    <% } %>

    <p><a href="index.jsp">Back to index</a></p>
</body>
</html>
