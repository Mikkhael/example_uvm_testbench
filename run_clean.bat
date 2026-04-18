@echo off
rmdir /S /Q  xsim.dir      || echo ""
rmdir /S /Q  qrun.out      || echo ""
del /F /Q    transcript    || echo ""
del /F /Q    *.log         || echo ""
del /F /Q    *.jou         || echo ""
del /F /Q    *.pb          || echo ""
del /F /Q    *.ini         || echo ""