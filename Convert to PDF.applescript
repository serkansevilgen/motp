-- Droplet: drag .org or .md files onto this app to convert to PDF
-- The convert.sh script must be in the same folder as this app.

on open droppedFiles
	-- Find convert.sh next to this app
	set appPath to POSIX path of (path to me)
	-- Remove trailing slash and go up to parent directory
	set scriptDir to do shell script "dirname " & quoted form of appPath
	set scriptPath to scriptDir & "/convert.sh"

	-- Check that convert.sh exists
	try
		do shell script "test -f " & quoted form of scriptPath
	on error
		display dialog "Error: convert.sh not found." & return & return & "Make sure convert.sh is in the same folder as this app:" & return & scriptDir buttons {"OK"} default button "OK" with icon stop
		return
	end try

	repeat with droppedFile in droppedFiles
		set filePath to POSIX path of droppedFile
		set fileName to do shell script "basename " & quoted form of filePath
		set fileExt to do shell script "echo " & quoted form of fileName & " | sed 's/.*\\.//' | tr '[:upper:]' '[:lower:]'"

		-- Validate file type
		if fileExt is not "org" and fileExt is not "md" then
			display dialog "Skipping \"" & fileName & "\" — only .org and .md files are supported." buttons {"OK"} default button "OK" with icon caution
		else
			try
				-- Run convert.sh with full PATH so it finds pandoc and xelatex
				set shellResult to do shell script "export PATH=\"/usr/local/bin:/opt/homebrew/bin:/Library/TeX/texbin:$PATH\"; " & quoted form of scriptPath & " " & quoted form of filePath & " 2>&1"
				-- PDF opens automatically via the script, just show success
				display notification "PDF generated for " & fileName with title "Text to PDF"
			on error errMsg
				display dialog "Conversion failed for " & fileName & ":" & return & return & errMsg buttons {"OK"} default button "OK" with icon stop
			end try
		end if
	end repeat
end open

-- When double-clicked without files
on run
	display dialog "Drag and drop .org or .md files onto this app to convert them to PDF." & return & return & "Both a PDF and a .tex file will be generated next to your source file." buttons {"OK"} default button "OK" with icon note
end run
