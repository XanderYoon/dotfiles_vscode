# Catppuccin Latte colors for Windows PowerShell in VS Code.
# PSReadLine 2.0 colors the gap after a token with Console.BackgroundColor.
# powershell.exe ScreenColors is 0x56: DarkYellow on DarkMagenta. ConPTY
# turns that into SGR 45, and the Latte ANSI palette draws magenta as #EA76CB.
# The next token sets foreground only, so the pink background stays.
# Reporting UnknownColor (-1) makes the gap omit a background sequence.
# Writes go straight to the terminal so SGR 49 is not swallowed.

if ($Host.Name -eq 'ConsoleHost' -and $Host.PrivateData) {
    $Host.PrivateData.ErrorForegroundColor    = 'DarkRed'
    $Host.PrivateData.ErrorBackgroundColor    = 'White'
    $Host.PrivateData.WarningForegroundColor  = 'DarkYellow'
    $Host.PrivateData.WarningBackgroundColor  = 'White'
    $Host.PrivateData.DebugForegroundColor    = 'DarkYellow'
    $Host.PrivateData.DebugBackgroundColor    = 'White'
    $Host.PrivateData.VerboseForegroundColor  = 'DarkCyan'
    $Host.PrivateData.VerboseBackgroundColor  = 'White'
    $Host.PrivateData.ProgressForegroundColor = 'DarkYellow'
    $Host.PrivateData.ProgressBackgroundColor = 'Gray'
}

if (Get-Module -ListAvailable -Name PSReadLine) {
    Import-Module PSReadLine -ErrorAction SilentlyContinue

    # Windows PowerShell 5.1 has no $IsWindows. Its absence means Windows.
    # The console proxy is the Windows PSReadLine 2.0 gap fix. PowerShell 7
    # on macOS and Linux already resets background between tokens.
    $onWindows = -not (Test-Path -Path variable:IsWindows) -or $IsWindows
    if ($onWindows -and -not ('LatteReadLineConsole' -as [type])) {
        $psrlDll = Join-Path (Split-Path (Get-Module PSReadLine).Path) 'Microsoft.PowerShell.PSReadline.dll'
        Add-Type -ReferencedAssemblies $psrlDll -TypeDefinition @'
using System;
using System.Text;

public sealed class LatteReadLineConsole : Microsoft.PowerShell.Internal.IConsole
{
    private readonly Microsoft.PowerShell.Internal.IConsole _inner;
    private const string ResetBackground = "\u001b[49m";

    public LatteReadLineConsole(Microsoft.PowerShell.Internal.IConsole inner)
    {
        if (inner == null) throw new ArgumentNullException("inner");
        _inner = inner;
    }

    public ConsoleColor BackgroundColor
    {
        get { return (ConsoleColor)(-1); }
        set { }
    }

    public ConsoleColor ForegroundColor
    {
        get { return _inner.ForegroundColor; }
        set { _inner.ForegroundColor = value; }
    }

    public void Write(string value)
    {
        if (string.IsNullOrEmpty(value)) return;
        Console.Write(ResetBackground);
        Console.Write(value);
    }

    public void WriteLine(string value)
    {
        Console.Write(ResetBackground);
        Console.WriteLine(value ?? string.Empty);
    }

    public void BlankRestOfLine()
    {
        Console.Write(ResetBackground);
        Console.Write("\u001b[K");
    }

    public ConsoleKeyInfo ReadKey() { return _inner.ReadKey(); }
    public bool KeyAvailable { get { return _inner.KeyAvailable; } }
    public int CursorLeft { get { return _inner.CursorLeft; } set { _inner.CursorLeft = value; } }
    public int CursorTop { get { return _inner.CursorTop; } set { _inner.CursorTop = value; } }
    public int CursorSize { get { return _inner.CursorSize; } set { _inner.CursorSize = value; } }
    public bool CursorVisible { get { return _inner.CursorVisible; } set { _inner.CursorVisible = value; } }
    public int BufferWidth { get { return _inner.BufferWidth; } set { _inner.BufferWidth = value; } }
    public int BufferHeight { get { return _inner.BufferHeight; } set { _inner.BufferHeight = value; } }
    public int WindowWidth { get { return _inner.WindowWidth; } set { _inner.WindowWidth = value; } }
    public int WindowHeight { get { return _inner.WindowHeight; } set { _inner.WindowHeight = value; } }
    public int WindowTop { get { return _inner.WindowTop; } set { _inner.WindowTop = value; } }
    public Encoding OutputEncoding { get { return _inner.OutputEncoding; } set { _inner.OutputEncoding = value; } }
    public void SetWindowPosition(int left, int top) { _inner.SetWindowPosition(left, top); }
    public void SetCursorPosition(int left, int top) { _inner.SetCursorPosition(left, top); }
    public void ScrollBuffer(int lines) { _inner.ScrollBuffer(lines); }
    public void SaveCursor() { _inner.SaveCursor(); }
    public void RestoreCursor() { _inner.RestoreCursor(); }
}
'@
    }

    if ($onWindows) {
        $readLineType = [Microsoft.PowerShell.PSConsoleReadLine]
        $bind = [Reflection.BindingFlags]'Instance,Static,NonPublic,Public'
        $singleton = $readLineType.GetField('_singleton', $bind).GetValue($null)
        $consoleField = $readLineType.GetField('_console', $bind)
        $currentConsole = $consoleField.GetValue($singleton)
        if ($currentConsole -isnot [LatteReadLineConsole]) {
            $consoleField.SetValue($singleton, (New-Object LatteReadLineConsole $currentConsole))
        }
    }

    $esc = [char]27
    Set-PSReadLineOption -Colors @{
        ContinuationPrompt = '#4C4F69'
        Default            = '#4C4F69'
        Command            = '#1E66F5'
        Parameter          = '#6C6F85'
        String             = '#40A02B'
        Operator           = '#179299'
        Variable           = '#EA76CB'
        Number             = '#FE640B'
        Type               = '#DF8E1D'
        Member             = '#04A5E5'
        Comment            = '#9CA0B0'
        Keyword            = '#8839EF'
        Error              = '#D20F39'
        Emphasis           = '#DF8E1D'
        Selection          = "$esc[38;2;76;79;105;48;2;172;176;190m"
    }
    $predict = Get-Command Set-PSReadLineOption
    if ($predict.Parameters.ContainsKey('PredictionSource')) {
        Set-PSReadLineOption -PredictionSource None
    }
}
