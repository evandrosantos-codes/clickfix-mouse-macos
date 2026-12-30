// Autoteste do MouseDriver. Só regrava o ajuste que o próprio macOS já guardou.
precondition(MouseDriver.primaryClick == 1 && MouseDriver.secondaryClick == 2)
let choice = MouseDriver.systemChoice
precondition(choice == 1 || choice == 2, "ajuste inesperado: \(choice)")
let result = MouseDriver.setRightSide(choice)
precondition(result.applied == result.found, "driver recusou o ajuste: \(result)")
print("OK: \(result.found) mouse(s) compatível(is)")
