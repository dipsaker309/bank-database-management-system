from tabulate import tabulate


def print_table(rows, headers):
    """
    Print query result in table format.
    """
    if not rows:
        print("No records found.")
        return

    print(tabulate(rows, headers=headers, tablefmt="grid"))


def pause():
    """
    Pause screen until user presses Enter.
    """
    input("\nPress Enter to continue...")


def print_success(message):
    print(f"\nSUCCESS: {message}")


def print_error(message):
    print(f"\nERROR: {message}")