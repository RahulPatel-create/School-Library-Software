# JSP Files Mapping: borrowed-books.jsp & return-book.jsp

## File Locations
- **borrowed-books.jsp**: `c:\JavaFiles\SchoolLibrarySoftware\src\main\webapp\WEB-INF\jsp\borrowed-books.jsp`
- **return-book.jsp**: `c:\JavaFiles\SchoolLibrarySoftware\src\main\webapp\WEB-INF\jsp\return-book.jsp`

## Navigation Relationship
Both files share the same navigation structure and are interconnected through:
1. **Navigation Links**: Both files have identical navbar with links to Home, Books, Users, Borrowed Books, and Reports
2. **Cross-Page Links**: 
   - `borrowed-books.jsp` has quick action link to `return-book.jsp`
   - `return-book.jsp` has back link to `borrowed-books.jsp`

## Functional Mapping

### borrowed-books.jsp - Overview & Management
**Primary Purpose**: Comprehensive view and management of all borrowed books

#### Key Features:
1. **Status Dashboard**: 
   - All Records count
   - Currently Borrowed count  
   - Overdue count
   - Returned count

2. **Filter Capabilities**:
   - Filter by status (All, BORROWED, OVERDUE, RETURNED)
   - Search functionality by user name, book title, or ID

3. **Data Display**:
   - Table showing: ID, User ID, Book ID, Borrow Date, Due Date, Return Date, Status, Actions
   - Color coding for overdue items (red background)
   - Status badges with appropriate styling

4. **Return Functionality**:
   - **Inline Modal**: Built-in return modal for quick processing
   - Modal shows: Book name, Borrower, Borrow date, Due date
   - Return date input field

### return-book.jsp - Dedicated Return Processing
**Primary Purpose**: Focused interface for processing book returns

#### Key Features:
1. **Search Interface**:
   - Dedicated search for finding borrowed books to return
   - Auto-search functionality (triggers after 2 characters)

2. **Active Books Display**:
   - Shows only currently borrowed books (status: BORROWED)
   - Enhanced table with Author column and Days Overdue calculation
   - Visual overdue indicators

3. **Detailed Return Modal**:
   - **More Comprehensive**: Shows book info, borrower info, and borrowing details in separate cards
   - **Return Notes**: Optional textarea for condition notes
   - **Overdue Warning**: Special warning section for overdue books
   - **Enhanced UX**: Better layout and more detailed information

## Data Structure Mapping

### Common Data Model
Both files use similar data structure for borrowed books:

```javascript
{
    id: number,
    user: {name: string, email: string},
    book: {title: string, author: string},
    borrowedDate: string (ISO date),
    dueDate: string (ISO date),
    returnDate: string|null,
    status: "BORROWED"|"RETURNED"
}
```

### API Endpoints Used
1. **borrowed-books.jsp**:
   - `GET /api/borrowed-books` - Get all borrowed books
   - `PUT /api/borrowed-books/return/{id}` - Return a book

2. **return-book.jsp**:
   - `GET /api/borrowed-books/active` - Get only active borrowed books
   - `PUT /api/borrowed-books/return/{id}` - Return a book with notes

## JavaScript Function Mapping

### Shared Functions (Similar Implementation):
- `loadBorrowedBooks()` - Fetch data from API
- `loadSampleData()` - Load demo data when API unavailable
- `displayBorrowedBooks()` - Render table data
- `calculateDaysOverdue()` - Calculate overdue days
- `formatDate()` - Format date strings
- `closeReturnModal()` - Close return modal

### borrowed-books.jsp Specific Functions:
- `updateCounts()` - Update status count cards
- `filterByStatus()` - Filter books by status
- `showOverdueBooks()` - Show only overdue books
- `filterBorrowedBooks()` - General search filter
- `returnBook()` - Simple return with date input

### return-book.jsp Specific Functions:
- `searchBorrowedBooks()` - Dedicated search function
- `initiateReturn()` - Advanced return process with detailed modal
- `confirmReturn()` - Return with notes capability

## User Experience Flow

### From borrowed-books.jsp:
1. User sees overview of all borrowed books
2. Can filter by status or search
3. Quick return via "Return" button → Simple modal with return date
4. Or navigate to return-book.jsp for detailed processing

### From return-book.jsp:
1. User searches for specific borrowed book
2. Views detailed return information
3. Can add return notes
4. Gets overdue warnings if applicable
5. Processes return with comprehensive confirmation

## Integration Points

### Shared Resources:
- Same CSS stylesheet (`${pageContext.request.contextPath}/css/style.css`)
- Same FontAwesome icons
- Similar modal styling and JavaScript patterns

### Navigation Flow:
1. **borrowed-books.jsp → return-book.jsp**: Via "Return Book" quick action link
2. **return-book.jsp → borrowed-books.jsp**: Via "Back to Borrowed Books" link
3. Both can be accessed from main navigation

### Data Synchronization:
- Both files refresh data after return operations
- Sample data structure is consistent between files
- API endpoints maintain data consistency

## Recommendations for Integration:

1. **Consistent Data Model**: Both files should use the same API response format
2. **Shared JavaScript Library**: Common functions could be extracted to a shared JS file
3. **State Management**: Consider URL parameters to maintain filter states when navigating between pages
4. **Error Handling**: Implement consistent error handling patterns across both files
5. **Loading States**: Add loading indicators for better UX during API calls