/*
 * The Windows calls the game makes for its window and text input
 * (user32's SetWindowLong and CallWindowProc, Imm32's ImmGetContext and
 * ImmAssociateContext) are mapped here by "Stardew Valley.exe.config":
 * they do nothing on Linux, and returning 0 is what the game expects.
 */
long ret0(void)
{
	return 0;
}
