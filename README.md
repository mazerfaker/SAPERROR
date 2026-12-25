# SAPERROR 1.3.2 · Windows x64

[Завантажити збірку з GitHub](https://github.com/mazerfaker/SAPERROR/archive/refs/heads/build-1.3.2.zip)

Розпакуйте завантажений архів, відкрийте папку parts та розпакуйте SAPERROR_132_Win64.zip.001 через 7-Zip. Усі 22 частини мають бути в одній папці.

Розпакуйте архів повністю й запустіть SAPERROR.exe. Залиште SAPERROR.pck поруч із грою.

- Прибрано стартове попередження та слоган у меню.
- Досягнення зберігаються без спливних повідомлень.
- У журналі можна гортати босів колесом миші. Стрілки стали меншими.
- У вільній грі та нескінченному режимі перша складність має назву «Легко».
- Додано статистику перемог у класичному режимі за розмірами поля. Облік починається з версії 1.3.2.

Гра містить спалахи світла, раптові звуки й ефекти CRT.

## Windows без 7-Zip

Відкрийте командний рядок cmd у папці, що містить README.md і папку parts. Виконайте команду для об’єднання частин у порядку нумерації.

```bat
copy /b parts\SAPERROR_132_Win64.zip.001+parts\SAPERROR_132_Win64.zip.002+parts\SAPERROR_132_Win64.zip.003+parts\SAPERROR_132_Win64.zip.004+parts\SAPERROR_132_Win64.zip.005+parts\SAPERROR_132_Win64.zip.006+parts\SAPERROR_132_Win64.zip.007+parts\SAPERROR_132_Win64.zip.008+parts\SAPERROR_132_Win64.zip.009+parts\SAPERROR_132_Win64.zip.010+parts\SAPERROR_132_Win64.zip.011+parts\SAPERROR_132_Win64.zip.012+parts\SAPERROR_132_Win64.zip.013+parts\SAPERROR_132_Win64.zip.014+parts\SAPERROR_132_Win64.zip.015+parts\SAPERROR_132_Win64.zip.016+parts\SAPERROR_132_Win64.zip.017+parts\SAPERROR_132_Win64.zip.018+parts\SAPERROR_132_Win64.zip.019+parts\SAPERROR_132_Win64.zip.020+parts\SAPERROR_132_Win64.zip.021+parts\SAPERROR_132_Win64.zip.022 SAPERROR_132_Win64.zip
certutil -hashfile SAPERROR_132_Win64.zip SHA256
```

Звірте результат із SHA256SUMS.txt. Розпакуйте SAPERROR_132_Win64.zip у нову папку.
