INSERT INTO dbo.mSysTable
        ( wItemCode ,
          wDesc ,
          wValue ,
          wType ,
          wCompNo ,
          wIsEditByUser ,
          wLocationGrp
        )
VALUES  ( 'BookCoins_API_URL' , -- wItemCode - varchar(50)
          N'BookCoins API URL' , -- wDesc - nvarchar(100)
          N'https://api.bookcoins.com' , -- wValue - nvarchar(3000)
          'COMP_CTRL' , -- wType - varchar(10)
          0 , -- wCompNo - int
          0 , -- wIsEditByUser - smallint
          ''  -- wLocationGrp - varchar(15)
        )

INSERT INTO dbo.mSysTable
        ( wItemCode ,
          wDesc ,
          wValue ,
          wType ,
          wCompNo ,
          wIsEditByUser ,
          wLocationGrp
        )
VALUES  ( 'BookCoins_Sign_KEY' , -- wItemCode - varchar(50)
          N'BookCoin license key for call API' , -- wDesc - nvarchar(100)
          N'MIICdQIBADANBgkqhkiG9w0BAQEFAASCAl8wggJbAgEAAoGBAIkqotSl46nqAAxUFJg/hhmWdz1hvypj40vZHusrrt5wEGzAL6UlQ8hTF+WasgukB4BYF2vI1ETi3sZalO7lcSq9pGhBJYLONnNjUcWC/IYBp0exIRaYQSi2cRTQv3q3KRDAnGY2/gF+vul6RB5TOQQYVXlIvcvsgeNMyJYtCyRFAgMBAAECgYB3Z1AbwNTwYqzsDn1nE1VPDPZ7zo00/4Mr0bPikEJHjFIf+SUAo/HffsX8r69yBrYo+YZZ45c06DF5hfzEAaOCf2J5aqPYlEDF2tMJhRZf8IccKzENZiB2wPWgiCkObfxip+sTIOCT+CJb+EbyyDau4Vox3itfvRV+MaNwA+ITeQJBAOHfkxOMEqjwYXCx475VK7s162GajkXKpPCLrZ1YMgRNxJfifY3+2rVPdHcVKSRiqI3xS/Y+qHHerffKcSHvGNcCQQCbdi0Ge4Lm69SHCs21nN/rrZqVfGN55dvDLx9lZxfGBc6l7oyN4HavM4GjBo7ywUDgf2Q32HQ9QTxtAqkUnPxDAkBrzLZ3B80ID+GRVXUqK5/5c1xpcsggCvz5SNCNXcBRSYRgMNpXYKClE8yz4MeH9AYZ6GWmmnTuE6bXsiiYV3J1AkALaFOLezqyyTFSK3fG0NkZiSaju3ntMvG6U9Xg8fyrmjd8s5F6w7LRzly/4rZQl9+z2YU4F9kHuaa+dQiFK7PTAkBil+2oBpU08a0h0ITkwCd0F/rPgy51Vkr/juQh6uSczMcqPf+eKTcAXlRK0E2zOUAQgpuXZygEy6X8cvwEsCOD' , -- wValue - nvarchar(3000)
          'COMP_CTRL' , -- wType - varchar(10)
          0 , -- wCompNo - int
          0 , -- wIsEditByUser - smallint
          ''  -- wLocationGrp - varchar(15)
        )