// This is a JavaScript fix for borrowed-books.jsp
// Add this code to the top of your script section, just after the contextPath declaration

document.addEventListener('DOMContentLoaded', function() {
    // Add click handlers directly to the return buttons
    const returnButtons = document.querySelectorAll('.btn-return');
    returnButtons.forEach(button => {
        button.addEventListener('click', function(e) {
            e.preventDefault();
            const id = this.getAttribute('data-id');
            returnBook(id);
        });
    });
    
    // Other initialization code...
});