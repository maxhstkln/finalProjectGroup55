import pygame
from sudoku_generator import SudokuGenerator

# defined constants

WIDTH = 540
BOARD_HEIGHT = 540
SCREEN_HEIGHT = 620
CELL_SIZE = 60


# Max: Cell keeps track of one square and handles its value, sketch, and drawing
class Cell:

    def __init__(self, value, row, col, screen):
        self.value = value
        self.row = row
        self.col = col
        self.screen = screen
        self.sketched = 0
        self.selected = False
        self.original = value != 0

    def set_cell_value(self, value):
        self.value = value

    def set_sketched_value(self, value):
        self.sketched = value

    def draw(self):
        x = self.col * CELL_SIZE
        y = self.row * CELL_SIZE

        if self.value != 0:
            font = pygame.font.Font(None, 42)
            text = font.render(str(self.value), True, "black")
            rect = text.get_rect(center=(x + 30, y + 30))
            self.screen.blit(text, rect)

        elif self.sketched != 0:
            font = pygame.font.Font(None, 24)
            text = font.render(str(self.sketched), True, "gray")
            self.screen.blit(text, (x + 6, y + 4))

        if self.selected:
            pygame.draw.rect(self.screen, "red", (x, y, CELL_SIZE, CELL_SIZE), 3)


# Tianxiang: Board sets up the puzzle and keeps all 81 Cell objects together
class Board:
    def __init__(self, width, height, screen, difficulty):
        self.width = width
        self.height = height
        self.screen = screen
        self.difficulty = difficulty
        self.selected_row = None
        self.selected_col = None

        if difficulty == "easy":
            removed = 30
        elif difficulty == "medium":
            removed = 40
        else:
            removed = 50

        # Max: this makes the full solution first then remove cells for the puzzle
        generator = SudokuGenerator(9, removed)
        generator.fill_values()

        self.solution = []

        for row in generator.get_board():
            self.solution.append(row.copy())

        generator.remove_cells()

        self.original = []

        for row in generator.get_board():
            self.original.append(row.copy())

        self.cells = []

        for row in range(9):
            cell_row = []

            for col in range(9):
                cell = Cell(self.original[row][col], row, col, screen)
                cell_row.append(cell)

            self.cells.append(cell_row)

    # Max: this function draws cells and the thicker 3x3 box lines
    def draw(self):
        self.screen.fill("white")

        for row in self.cells:
            for cell in row:
                cell.draw()

        for line in range(10):
            if line % 3 == 0:
                thick = 4
            else:
                thick = 1

            pos = line * CELL_SIZE

            pygame.draw.line(self.screen, "black", (0, pos), (WIDTH, pos), thick)
            pygame.draw.line(self.screen, "black", (pos, 0), (pos, BOARD_HEIGHT), thick)




    # Tianxiang: these methods handle selecting cells and figuring out where the player clicked
    def select(self, row, col):

        for cell_row in self.cells:
            for cell in cell_row:
                cell.selected = False


        self.selected_row = row
        self.selected_col = col
        self.cells[row][col].selected = True



    def click(self, x, y):
        if 0 <= x < WIDTH and 0 <= y < BOARD_HEIGHT:
            row = y // CELL_SIZE
            col = x // CELL_SIZE
            return row, col

        return None


    # Max: these methods handle the numbers the player sketches, places, clears, or resets
    def clear(self):
        if self.selected_row is None:
            return

        cell = self.cells[self.selected_row][self.selected_col]

        if not cell.original:
            cell.set_cell_value(0)
            cell.set_sketched_value(0)


    def sketch(self, value):
        if self.selected_row is None:
            return

        cell = self.cells[self.selected_row][self.selected_col]

        if not cell.original:
            cell.set_sketched_value(value)

    def place_number(self, value):
        if self.selected_row is None:
            return

        cell = self.cells[self.selected_row][self.selected_col]

        if not cell.original:
            cell.set_cell_value(value)
            cell.set_sketched_value(0)

    def reset_to_original(self):
        for row in range(9):
            for col in range(9):
                cell = self.cells[row][col]
                cell.set_cell_value(self.original[row][col])
                cell.set_sketched_value(0)

        self.selected_row = None
        self.selected_col = None

    # Tianxiang: these methods check the current board and compare it to the saved solution
    def is_full(self):
        for row in self.cells:
            for cell in row:
                if cell.value == 0:
                    return False

        return True

    def update_board(self):
        board = []

        for row in self.cells:
            new_row = []

            for cell in row:
                new_row.append(cell.value)

            board.append(new_row)

        return board

    def find_empty(self):
        for row in range(9):
            for col in range(9):
                if self.cells[row][col].value == 0:
                    return row, col

        return None

    def check_board(self):
        return self.update_board() == self.solution

    def move_selection(self, row_change, col_change):
        if self.selected_row is None:
            self.select(0, 0)
            return

        row = self.selected_row + row_change
        col = self.selected_col + col_change

        if row < 0:
            row = 0
        if row > 8:
            row = 8
        if col < 0:
            col = 0
        if col > 8:
            col = 8

        self.select(row, col)



# Tianxiang: these helper functions draw the buttons and the different game screens
def draw_button(screen, rect, text):
    pygame.draw.rect(screen, "light gray", rect)
    pygame.draw.rect(screen, "black", rect, 2)

    font = pygame.font.Font(None, 28)
    word = font.render(text, True, "black")
    word_rect = word.get_rect(center=rect.center)
    screen.blit(word, word_rect)



# Tianxiang: The start screen just lets the player pick a difficulty (easy, medium, hard)
def draw_start_screen(screen):
    screen.fill("white")

    title_font = pygame.font.Font(None, 58)
    title = title_font.render("Welcome to Sudoku", True, "black")
    title_rect = title.get_rect(center=(WIDTH // 2, 150))
    screen.blit(title, title_rect)

    text_font = pygame.font.Font(None, 36)
    text = text_font.render("Select Game Mode:", True, "black")
    text_rect = text.get_rect(center=(WIDTH // 2, 250))
    screen.blit(text, text_rect)

    easy = pygame.Rect(70, 330, 120, 55)
    medium = pygame.Rect(210, 330, 120, 55)
    hard = pygame.Rect(350, 330, 120, 55)

    draw_button(screen, easy, "EASY")
    draw_button(screen, medium, "MEDIUM")
    draw_button(screen, hard, "HARD")

    return easy, medium, hard


def draw_game_buttons(screen):

    reset = pygame.Rect(70, 555, 120, 45)
    restart = pygame.Rect(210, 555, 120, 45)
    exit_button = pygame.Rect(350, 555, 120, 45)

    draw_button(screen, reset, "RESET")
    draw_button(screen, restart, "RESTART")
    draw_button(screen, exit_button, "EXIT")

    return reset, restart, exit_button


def draw_end_screen(screen, won):

    screen.fill("white")

    font = pygame.font.Font(None, 70)

    if won:
        text = font.render("Game Won!", True, "black")
    else:
        text = font.render("Game Over :(", True, "black")

    rect = text.get_rect(center=(WIDTH // 2, 220))
    screen.blit(text, rect)

    button = pygame.Rect(195, 320, 150, 55)

    if won:
        draw_button(screen, button, "EXIT")
    else:
        draw_button(screen, button, "RESTART")

    return button





# Max: main controls which screen is showing and runs the main game/event loop
def main():
    pygame.init()

    screen = pygame.display.set_mode((WIDTH, SCREEN_HEIGHT))
    pygame.display.set_caption("Sudoku")
    clock = pygame.time.Clock()

    state = "start"
    board = None
    running = True

    while running:
        if state == "start":
            easy_button, medium_button, hard_button = draw_start_screen(screen)

        elif state == "game":
            board.draw()
            reset_button, restart_button, exit_button = draw_game_buttons(screen)

        elif state == "win":
            end_button = draw_end_screen(screen, True)

        elif state == "lose":
            end_button = draw_end_screen(screen, False)

        pygame.display.flip()

        # All mouse and keyboard controls are handled here
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False

            elif state == "start":
                if event.type == pygame.MOUSEBUTTONDOWN:
                    if easy_button.collidepoint(event.pos):
                        board = Board(WIDTH, BOARD_HEIGHT, screen, "easy")
                        state = "game"

                    elif medium_button.collidepoint(event.pos):
                        board = Board(WIDTH, BOARD_HEIGHT, screen, "medium")
                        state = "game"

                    elif hard_button.collidepoint(event.pos):
                        board = Board(WIDTH, BOARD_HEIGHT, screen, "hard")
                        state = "game"

            elif state == "game":
                if event.type == pygame.MOUSEBUTTONDOWN:
                    spot = board.click(event.pos[0], event.pos[1])

                    if spot is not None:
                        board.select(spot[0], spot[1])

                    elif reset_button.collidepoint(event.pos):
                        board.reset_to_original()

                    elif restart_button.collidepoint(event.pos):
                        state = "start"

                    elif exit_button.collidepoint(event.pos):
                        running = False

                elif event.type == pygame.KEYDOWN:
                    if pygame.K_1 <= event.key <= pygame.K_9:
                        value = event.key - pygame.K_0
                        board.sketch(value)

                    elif event.key == pygame.K_RETURN:
                        if board.selected_row is not None:
                            cell = board.cells[board.selected_row][board.selected_col]

                            if cell.sketched != 0:
                                board.place_number(cell.sketched)

                                if board.is_full():
                                    if board.check_board():
                                        state = "win"
                                    else:
                                        state = "lose"

                    elif event.key == pygame.K_BACKSPACE or event.key == pygame.K_DELETE:
                        board.clear()

                    elif event.key == pygame.K_UP:
                        board.move_selection(-1, 0)

                    elif event.key == pygame.K_DOWN:
                        board.move_selection(1, 0)

                    elif event.key == pygame.K_LEFT:
                        board.move_selection(0, -1)

                    elif event.key == pygame.K_RIGHT:
                        board.move_selection(0, 1)

            elif state == "win":
                if event.type == pygame.MOUSEBUTTONDOWN:
                    if end_button.collidepoint(event.pos):
                        running = False

            elif state == "lose":
                if event.type == pygame.MOUSEBUTTONDOWN:
                    if end_button.collidepoint(event.pos):
                        state = "start"

        clock.tick(60)

    pygame.quit()




if __name__ == "__main__":
    main()



