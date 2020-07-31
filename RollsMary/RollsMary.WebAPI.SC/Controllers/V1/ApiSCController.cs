using System;
using System.Collections.Generic;
using System.Configuration;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Printing;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.Cors;
using System.Web.Http.Results;
using System.Xml.Linq;
using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using QRCoder;
using RollsMary.Data.Infos.IVR;
using RollsMary.Data.Infos.SMS;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.WebAPI.SC.DataContext.ApiSCDataContext;
using RollsMary.WebAPI.SC.DataContext.CRMApiSCDataContext;
using RollsMary.WebAPI.SC.DataContext.RequestModel;
using RollsMary.WebAPI.SC.DataContext.Rollsmary_SyncDataContext;
using RollsMary.WebAPI.SC.Models;
using RollsMary.WebAPI.SC.Models.RequestModel;
using RollsMary.WebAPI.SC.Models.ResponseModel;
using RollsMary.WebAPI.SC.Service;
using RollsMary.Share.Resources;
using Newtonsoft.Json.Linq;

namespace RollsMary.WebAPI.SC.Controllers.V1 {

    public class ApiSCController : ApiController {
        Service.WebApiInfo _webApiInfo = new Service.WebApiInfo();
        SMSInfo _smsInfo = new SMSInfo();
        IVRInfo _IVRInfo = new IVRInfo();

        //write db        
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        private string __errMsg = string.Empty;
        private int? __errNo = 0;

        #region Key


        private const string __publickey_SC_XML = "-----BEGIN PUBLIC KEY-----"
                                            + "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCroL6e0rWJdFZua4CfyYlb9fCi"
                                            + "Z1NvUM5GA0VAEps3iCiz0NcKaogwAOdoUjD4QggwMp/iwJ446BQ2vHvPtcnLzvDw"
                                            + "Wgp3yq0n/ok+V16oIIT1UK+h1t2kR1ZuuPIXmjuYSi+pvkgSJTC2VnHAkNXfMEY4"
                                            + "ifGmcQdgp5OIxmGmRwIDAQAB"
                                            + "-----END PUBLIC KEY-----";
        private const string __publickey_SC = "BgIAAACkAABSU0ExAAQAAAEAAQBHpmHGiJOnYAdxpvGJOEYw39WQwHFWtjAlEki+qS9KmDuaF/K4blZHpN3Woa9Q9YQgqF5XPon+J63Kdwpa8PDOy8m1z3u8NhToOJ7A4p8yMAhC+DBSaOcAMIhqCtfQsyiIN5sSQEUDRs5Qb1NnovD1W4nJn4BrblZ0ibXSnr6gqw==";
        private const string __privatekey_SC = "BwIAAACkAABSU0EyAAQAAAEAAQBHpmHGiJOnYAdxpvGJOEYw39WQwHFWtjAlEki+qS9KmDuaF/K4blZHpN3Woa9Q9YQgqF5XPon+J63Kdwpa8PDOy8m1z3u8NhToOJ7A4p8yMAhC+DBSaOcAMIhqCtfQsyiIN5sSQEUDRs5Qb1NnovD1W4nJn4BrblZ0ibXSnr6gq7HBIOr6aXZ5y1cm2MQXnCSbOFipS4PqhFtRZxbxU71kmUrhp9KWga+4YUY3aACZllVZyG2wrhf8LJjWSQwd3dt3rTO48BrYMELLTZzP1EoZ9eMNabclVLfGlog0hcZlL3cwRpY8QNpKpNniUd5oyI8FHKjeVzdh1JVHmuQxFdbHUWZxMLeXGQN3Wg983CtPc/hhB3PaInLFH9/UU3wwEQsxaTv2hgdKuUaMjGJkktBKAeIJD2U8sH62j0gt52Z2pGWAq2pQMkuN95xnE+V3XYPftArnRyhN0e4rK96f9LA2WjOVUkNE8WweDl21k6F/4xeB3/zHpqyI9i4H5MQYWVmiMIcBU4da5xPKGSaG8FO8Huh7xFJjzBGwv+lxC0UApK8qNT7n1na7lCoFDL/nqsXEONVBRGGhEG19JRqt9sEkoeWp0qzJG76vb1eT3EbTXq06p+uM8QNaU5tn+NYYNz5wUzVPyvhfk904a6fUG7hV3tOm9V8VG3vntN/hAPhXLF7VzTqklkwUFVkEaya70SCEeqOTKQo0czJJOxW9FuFDHvcH/b569e/JPrGPeqJdrQemypaGDIuLOkMA69n94Fc=";

        private const string __publickey_SUN_XML = "-----BEGIN PUBLIC KEY-----"
                                                + "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQChoE6Jb8I5r26H+NOLostSPL7T"
                                                + "brBvAJK+ESe5/1OXC6iYRw08mu7EPjINLB+7cTfKRLQ/zut6GG4OtqQOnc+fHq0X"
                                                + "gV9VEBaYhWLAkS3x2Dd7vuZsi8FJcnzQmKssvAJwryCFr7arYd//wYrxf5qAFNHn"
                                                + "GUBQ/kNZAnCMH9ykqQIDAQAB"
                                                + "-----END PUBLIC KEY-----";
        private const string __publickey_SUN = "BgIAAACkAABSU0ExAAQAAAEAAQCppNwfjHACWUP+UEAZ59EUgJp/8YrB/99hq7avhSCvcAK8LKuY0HxyScGLbOa+ezfY8S2RwGKFmBYQVV+BF60en8+dDqS2Dm4YeuvOP7REyjdxux8sDTI+xO6aPA1HmKgLl1P/uScRvpIAb7Bu0748Usuii9P4h26vOcJviU6goQ==";
        private const string __privatekey_SUN = "BwIAAACkAABSU0EyAAQAAAEAAQCppNwfjHACWUP+UEAZ59EUgJp/8YrB/99hq7avhSCvcAK8LKuY0HxyScGLbOa+ezfY8S2RwGKFmBYQVV+BF60en8+dDqS2Dm4YeuvOP7REyjdxux8sDTI+xO6aPA1HmKgLl1P/uScRvpIAb7Bu0748Usuii9P4h26vOcJviU6goWUnq+9Ku0+OrFRG+UZgPLdWLE1YPsS0yZAMCz2HKsUKZ1JyFFErbqsAygQPeklwIuenhrVusToICjjUe/WSjtr1nVuVhFkHW2UEyW14spUUZjEAzfO0peFTTBfbS1q+DuBAGOc3ywELgqPj946GmZgWmdiy+H7shHMiCmhK4FC9/WWL8yUA0GObd9ehdeusLKmR9C3lsOc2WZiFTHdBX441pX14GnEp9cxl922i1iDoQ4GlW1G/tRq7BqGWo16FQ1Hv34VWACpAaNMgYzcVZHU6XTvCPx0vOJbtGgYFuyXmxRSnx3F8Fzo+nVyundRdKaHYQu8a+4lyOKKtV11r6yui/yoYk6NuO60M5Kav29du+3ESOVx+jxBgDUkywZoLI7sRscjOl4jbBfPlAaZlfa+P+zGBMJk+3vn1K75gGlCkYf+M/i64ATnbsMqFTBFyliKZelbM7DEH2NDLn2nQ1Vk6h/TZe/EJWnpNzO1tgGniszrwm4HkIrQB5HpQmEujIyjuc4WTF6MxogOqAdICIGBYA4yma8t71v6L0EUTZgLAyukQ+6Naa3LFKX2/iL2Jic8T36P806m7d/NSCO4Pp40=";

        private const string __publickey_IPAD3BO_XML = "-----BEGIN PUBLIC KEY-----"
                                                    + "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCk0H1P8lb+ZiYYGD7HtwWJX9LZ"
                                                    + "irWN99n9xlIBuiPa0aYEHwQEfJSJHus0w1XWJ9x0/FWWhshR06bkRMZn9Tfe05S2"
                                                    + "IFdwQ3I/bDtgb946Jx02n+tbN8mYEPIQqdZMxS3/HLndZYsdOJP4LFDHED9D8KMJ"
                                                    + "fcz3FQuetVQxjgX8iQIDAQAB"
                                                    + "-----END PUBLIC KEY-----";
        private const string __publickey_IPAD3BO = "BgIAAACkAABSU0ExAAQAAAEAAQCJ/AWOMVS1ngsV98x9CaPwQz8Qx1As+JM4HYtl3bkc/y3FTNapEPIQmMk3W+ufNh0nOt5vYDtsP3JDcFcgtpTT3jf1Z8ZE5KbTUciGllX8dNwn1lXDNOseiZR8BAQfBKbR2iO6AVLG/dn3jbWK2dJfiQW3xz4YGCZm/lbyT33QpA==";
        private const string __privatekey_IPAD3BO = "BwIAAACkAABSU0EyAAQAAAEAAQCJ/AWOMVS1ngsV98x9CaPwQz8Qx1As+JM4HYtl3bkc/y3FTNapEPIQmMk3W+ufNh0nOt5vYDtsP3JDcFcgtpTT3jf1Z8ZE5KbTUciGllX8dNwn1lXDNOseiZR8BAQfBKbR2iO6AVLG/dn3jbWK2dJfiQW3xz4YGCZm/lbyT33QpHfSnPHUPkGByjx7EFNw0UPEitQ+ogsc9SpvtjZQ2kbD81f8mRv9uHUpXDJznclZxSQEF0kPkkVSUgyFj8GgRuf/aDDBdhct4bD5t5x6XVv2hpVTa5G3P4cmxViTHM1O+nLf0Zy5V8Fwli/YUuHzLIb/wNj7CbQIrgfQMD1W/262qR+CvMoyoP48Hh44obZvREkf+q4sAyBrdGXp3Gn/HnePOsGwCXlkXwiCSp+CEB3zt8wAtP1sGSSMHZUjwYlKSk2FOdpBly1h/PJ1FEG7H7lwNCba7xVR6KTtETbBegLpTBogBcISWVSQyLuQqS7GxEP9oeIQXCiGiBxC7wKt4SNVBkZafu6lzkPW2S88n6TJSzjNnXziSmDj7sMOsW5CmaiMo2IqhRwzgG2Xd7jet0Lc8YR9TgsR/Ue2TW9uqk7VpYK6FC5pu1A8e1UN4zWxBdNbpahGliErECMWWJH+gfI/FJvg/bhFrd8fp7rv7KqJe0jQoaNYK9IvJs4NDHXOsLLOowu2n9UK5HAFecTQCjHEqhU7KMsDuqPp+3hK0H6Xr0IijrfrG+PO9k18y4DTx/08bIBStSrduku2Teyjg0c=";


        private const string __publickey_BTM_XML = "-----BEGIN PUBLIC KEY-----"
                                                + "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDTCgO10eQS1ANAki5Av6TILOTJ"
                                                + "cHfZxzDjE77+dP5/DzSxUnOBRbP5SGVtjkUPHsnxrvZ6UOvVf3ZavjeAfkuztomB"
                                                + "9RZF0ZLX3f9/pumtvzQQ8bgDMi5Td+QFJ2egru8KEkKi4vlrAP0gn2fODMldx6mF"
                                                + "L9wCaTnAEnmfcYITfQIDAQAB"
                                                + "-----END PUBLIC KEY-----";
        private const string __publickey_BTM = "BgIAAACkAABSU0ExAAQAAAEAAQB9E4Jxn3kSwDlpAtwvhanHXckMzmefIP0Aa/niokISCu+uoGcnBeR3Uy4yA7jxEDS/remmf//d15LRRRb1gYm2s0t+gDe+WnZ/1etQevau8ckeD0WObWVI+bNFgXNSsTQPf/50/r4T4zDH2XdwyeQsyKS/QC6SQAPUEuTRtQMK0w==";
        private const string __privatekey_BTM = "BwIAAACkAABSU0EyAAQAAAEAAQB9E4Jxn3kSwDlpAtwvhanHXckMzmefIP0Aa/niokISCu+uoGcnBeR3Uy4yA7jxEDS/remmf//d15LRRRb1gYm2s0t+gDe+WnZ/1etQevau8ckeD0WObWVI+bNFgXNSsTQPf/50/r4T4zDH2XdwyeQsyKS/QC6SQAPUEuTRtQMK06d5MpeSrIiRObIFLM6t/2Eh7hHciwcrWr0RCSANm2li83cZ7B/YRczXCExmcYCfU/DSBHpAtDWxFlr/9bdFBfg75kwORObPpnFDDVslEjeQlrjJJKYem6cFvCVwhd69ocEajaVgY2ilSjfLcAopAoXxJdwifbNV3bEuj2OCKNTZyQ8sAnTp6Eu4FFHV1eEncNwmw24yBT/ZaToe/8ZyNRgByVX4NlgatfZ4IRJMhI4660/vg/7WBDPzWLyhXko/03PQCrC3Q7LjBdXY0E2vAsTKgXpjP4aIdhv5lv429dP6XMY3cz410EH17NmXyZLICCr/ZLaDkEIykYTN6iq8S2+YXgx6O+YuazPwegCzu8fxeyjLJYzC6ndJsVrKxHKREnTw6F30//9sNf/g3Wdub4eXbh0iSk3kq25CVN//Zp2L7cdvj2HsEI82F/LVaC2SlSRMg+h0dIjptEdnBSXpvFQMqNpjDPVSTng+Fr9QDZB0fBKaUhzx4Rqq8kYOHCZNmTP2OTAUrYhi/a/QYT5X6P9YK0AtH3oglmCg584ElzQidrgl3hPzP1DF5x8mfFDewThrnGu5bMNYY5kAFOq00Jo=";


        private const string __privateKey_SUNTRIP = __privatekey_SC;

        private const string __publickey_PIT_XML = "-----BEGIN PUBLIC KEY-----"
                                                   + "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCt6/+9x3QbZPrpIiS0amTh8aun"
                                                   + "bfSB8Uafw4ILWGDJZ9YI0ph+iUhIComrwka62Fyunzv3/2CDJNmtNv0cVhWWC0X/"
                                                   + "zP7kJGE4ik90h68pbjzBJy8ojBCztj6dUIaGgbDoVaNqoLo65mDKnv3Vv/QY20kp"
                                                   + "VD223iFKxWS6uWx2sQIDAQAB"
                                                   + "-----END PUBLIC KEY-----";
        private const string __publickey_PIT = "BgIAAACkAABSU0ExAAQAAAEAAQCxdmy5umTFSiHetj1UKUnbGPS/1f2eymDmOrqgaqNV6LCBhoZQnT62sxCMKC8nwTxuKa+HdE+KOGEk5P7M/0ULlhVWHP02rdkkg2D/9zufrlzYukbCq4kKSEiJfpjSCNZnyWBYC4LDn0bxgfRtp6vx4WRqtCQi6fpkG3THvf/rrQ==";
        private const string __privatekey_PIT = "BwIAAACkAABSU0EyAAQAAAEAAQCxdmy5umTFSiHetj1UKUnbGPS/1f2eymDmOrqgaqNV6LCBhoZQnT62sxCMKC8nwTxuKa+HdE+KOGEk5P7M/0ULlhVWHP02rdkkg2D/9zufrlzYukbCq4kKSEiJfpjSCNZnyWBYC4LDn0bxgfRtp6vx4WRqtCQi6fpkG3THvf/rreuoIMfIU8sGsBgy40H5NvnZgV0HpQ1KNE2zI+hyVYsED0mPaCHWofab1i1yXPa5SUet5GH5uUqXR7qr9f7YJsPTd/SBjSjyELq0h7FXVcHnEK6ECmFiMpLvrmO1W91ZTSOMyb0uncqtR83JE4ZQlDKqcpSqadUT6RhUFq07kSbk6XfyX3i5lpLkNJnZJPJoCYaRtY9KRqJogMGRPXYPP43dFyF/m7KwPfdgfhGSHgnlfpA/JUJ0aFH5xCJU/adZwVUyYryj0AV8BT7Oj9p2dCdipNyHCAWa8QWM/tPW43ThEqhYlnBhzgCMuZdvNdmSmfcKTbAzOkkpUDw82WQtoKPM7hfOPwhr4p/dnH6m4rLFQM83+o+xI4Oj6u7i35k0c214DjJyKrrDrYLm3BtEOYWEzZ/s684AQbGlS5E0oVNH9RYbj+NKAL0pYgvmg5ysReqq4XA8HqH/drpBkTeVEDKm1j9w4Y8N9rfKTUKWPjlhmp+a/wxo3n0PvUYlTcGc/n05q/nxZjnQ2XL3uXFXoW8baOCwuLTgHtesrEE8oGOcb2lNm6KPVeSCi0/GUxgH0YXpuxH5bsPRUnepCfGov5s=";

        private const string __publickey_SCService = "BgIAAACkAABSU0ExAAgAAAEAAQDVmGfxNNdy13KdvQP2Mf9z7gwGSGWRZcA3AP3JOHvYNAQvbTEf4LTyyE74Hvzu4GEuR/wPXUatkdDphHRlKMzppqU117u6mveYz3DaLPEuL9WnGdbEjCrt4ola+BROgvOAtvkQV7Sa5My12th75YDq1lHgH6DShjlm/M7eITMO1iLCgL25oUT+OkLqyWjsYtFdZx8yOo/VW3PL/tVn3b51DfccR4TGd3pUukVr/JjAUfXpShJXnZllcvrnUHcNUxZX39gTGnQEuh577xMl9urIsYP274S/yu/LXRxji4dNFl5Ex47K00/Nu9dgDd1xpcGWa6NW6HdmQSLkTEsKIijG";
        private const string __privatekey_SCService = "BwIAAACkAABSU0EyAAgAAAEAAQDVmGfxNNdy13KdvQP2Mf9z7gwGSGWRZcA3AP3JOHvYNAQvbTEf4LTyyE74Hvzu4GEuR/wPXUatkdDphHRlKMzppqU117u6mveYz3DaLPEuL9WnGdbEjCrt4ola+BROgvOAtvkQV7Sa5My12th75YDq1lHgH6DShjlm/M7eITMO1iLCgL25oUT+OkLqyWjsYtFdZx8yOo/VW3PL/tVn3b51DfccR4TGd3pUukVr/JjAUfXpShJXnZllcvrnUHcNUxZX39gTGnQEuh577xMl9urIsYP274S/yu/LXRxji4dNFl5Ex47K00/Nu9dgDd1xpcGWa6NW6HdmQSLkTEsKIijGa2v5p5zNvPEAn8W4kotXOoSF/MG6/keWhdeeL02Ax0lEwYEo8pXsLxXM7eDl+5fowvPq/mytgFm8LCrBKd5ZsHGIXzBnynqQVZ1qNaLCsIch+TQbm4jSssovWPk1THI9Wf2xIcVZcQjc+gRD5cXS06l+e68kh2nSL6LkLUlXEf2/XKKGMmqTg8orwPWcsgJEY3oSMmkG3tjdVoMsLP9jrakOZL8Y9MLxD07cw6TiH3PXWINLMCzVSAq9+m6e3VyoX6ikdeSGKj80DY5UcVQUADpXnU1SujaqWQDlsHVKMWfQogGoYpSbyOjPr/SJD6p9OIOtdj+7JVZXsDtJvOlzyLUJ6tJmxMInX/cQnmEe6MTmF3q1UAb8frcyidiXfs0Jxif0jqFtfErjRW0+10piRCa25vQ8xeFdkk59Nf03RhwstcwF3GF8dlsSzsnnfFKAFsOj0Hfej0tAFKH/6z8Zyay0fxm1IsJ6R3McIFp+ecI0z1wDBuEefuLbBLJKu+6X5TTgJijbg63hKdZAnk0wBAvbbjFVDX3PbEW8wZUGFpcRQonmSk0llACPSb+B9fBRDjQCx2owlUOuvL2CZBFMpnbC1CEO88m+8xULdWdlGTSmuMftBxcNeKr58Wy+lXjRY3VhTnPmVAfC9oDgojEkWBKIpbN29dSeOjRBFaHuP8HAx3AF4DHhQRHde/tvfkAeLIj4kbvjDg/D6eM80yQjMt1WfzLmdVeq3dy4PjBe8Jpza0j9ah5SerzhHdJkRC/A/MuRRSrkjBphXYEL+Yde9n50DCYdiGq/zNL2OOw0uLHrNIws2doYWAO96YO2SmIBFWIm/O/a6508hWwNdss7ve3ppAcJr0sv2akWGTFJr24Mwp6qYQDhmS+8fgVE/fVgfxPqa8zjhm2voKO9O19tZSuN31TkWQRqJhVCCQUjpLD1KRdDa4lmEOW6xFWWiskzTb5Z4oIUtfNsz6C4Bp7TSYcXerC5JIL+viQY2gUDeH8ZEI8fjbtUDh3R+IYPlgiZLFBau+CvcyCcdVIcRa4srXOGImdV/a1SH3H+/PzdO4O0hvEVJHGq2CaBKdzQHMbbyUv3t5SMBOkxR3Zuwtnk4xmGQNcyqtw+eNPS3w5svs63kH9C/j33JjjQW6VCpyZdah5l++Djn14Cpt5pnwQXK7x+ujrGgMxSJJ2DwEwPeKk=";

        private const string __privatekey_SCService_XML = "-----BEGIN RSA PRIVATE KEY-----"
                                                   + "MIIEwAIBADANBgkqhkiG9w0BAQEFAASCBKowggSmAgEAAoIBAQDGKCIKS0zkIkFm"
                                                   + "d+hWo2uWwaVx3Q1g17vNT9PKjsdEXhZNh4tjHF3L78q/hO/2g7HI6vYlE+97HroE"
                                                   + "dBoT2N9XFlMNd1Dn+nJlmZ1XEkrp9VHAmPxrRbpUenfGhEcc9w11vt1n1f7Lc1vV"
                                                   + "jzoyH2dd0WLsaMnqQjr+RKG5vYDCItYOMyHezvxmOYbSoB/gUdbqgOV72Nq1zOSa"
                                                   + "tFcQ+baA84JOFPhaieLtKozE1hmn1S8u8SzacM+Y95q6u9c1pabpzChldITp0JGt"
                                                   + "Rl0P/EcuYeDu/B74TsjytOAfMW0vBDTYezjJ/QA3wGWRZUgGDO5z/zH2A72dctdy"
                                                   + "1zTxZ5jVAgMBAAECggEBAKl4D0zAg50kUsyAxjq6frwrFwSfad6mAl6f4+D7ZR5q"
                                                   + "XSanQqVb0Dgm9z3+Qn+Qt86+bA7f0tN4PtyqMtdAhhnj5NnCbnZHMekEjJS390vJ"
                                                   + "28Yc0NwpgSbYqnEkFfGGtIM73fz8/nEfUq39VWcihnOtLK5FHFJ1nCBzr+C7WlAs"
                                                   + "mQiWD4b40R0OVLuNH48QGX94AwXaGCS+/oIkubB6F4dJ054GuKDPbPO1FILiWb5N"
                                                   + "M8mKllXEuuUQZolrQxcp9bCkIwUJQhUmagRZ5FTfjStlbV87vaOgr22G48xr6hN/"
                                                   + "YPX9RAV+vC+Z4QBhqp7CDG6vSTEZFqnZL0uvCQek6e0CgYEA/RFXSS3koi/SaYck"
                                                   + "r3t+qdPSxeVDBPrcCHFZxSGx/Vk9ckw1+VgvyrLSiJsbNPkhh7DCojVqnVWQespn"
                                                   + "MF+IcbBZ3inBKiy8WYCtbP7q88Lol/vl4O3MFS/slfIogcFESceATS+e14WWR/66"
                                                   + "wfyFhDpXi5K4xZ8A8bzNnKf5a2sCgYEAyHPpvEk7sFdWJbs/dq2DOH2qD4n0r8/o"
                                                   + "yJuUYqgBotBnMUp1sOUAWao2ulJNnVc6ABRUcVSODTQ/KobkdaSoX6hc3Z5u+r0K"
                                                   + "SNUsMEuDWNdzH+Kkw9xOD/HC9Bi/ZA6prWP/LCyDVt3Y3gZpMhJ6Y0QCspz1wCvK"
                                                   + "g5NqMoaiXL8CgYEAl+67SrIE2+J+HuEGA1zPNMJ5flogHHNHesIitRl/tKzJGT/r"
                                                   + "/6EUQEuP3nfQo8MWgFJ858nOElt2fGHcBcy1LBxGN/01fU6SXeHFPPTmtiZEYkrX"
                                                   + "Pm1F40p8baGO9CfGCc1+l9iJMrd+/AZQtXoX5sToHmGeEPdfJ8LEZtLqCbUCgYEA"
                                                   + "wT/uoRVBNDqe1PV2s6WIElgkMaLggPbCB1Tmc05hdWPReJW+bPH5qngNFwftx7im"
                                                   + "NBllZ3ULFfO+yfMOIdTCdqZMEWSCvbyuQ5UwascCNA5R8PWBv0mPAJQlTUrmiUIR"
                                                   + "lxYGlcG8RWzPfQ1VMW7bCwQwTZ5A1inhrYPbKCbgNOUCgYEAvTvLdg1shTyd69rv"
                                                   + "/CZiFQFiSraD6b0DWBja2SyMNOuxuDTsOPbSzL9qiB0mDHR+9l6H+QuBXWEajOQq"
                                                   + "RZHL/MAvRGTSHeG8elIeav1Ia3Oa8F4wPrjc3apXdeYyf1bdMiMk0zzj6cMPDuO7"
                                                   + "kfiILB5Afm/7e90RQeEx4AVwx8A="
                                                   + "-----END RSA PRIVATE KEY-----";

        #endregion

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }


        #region Code for Test 
        ///// <summary>
        ///// http://localhost/RollsMary.WebAPI.SC/apiSC/v1/CreateKey/?keysize=1024&plainText=1234
        ///// 
        ///// --Convert xml to pem
        ///// https://superdry.apphb.com/tools/online-rsa-key-converter
        ///// </summary>
        ///// <param name="keysize">1024</param>
        ///// <param name="plainText">1234</param>
        ///// <returns></returns>
        //[HttpPost]
        //public Tuple<string, string, string, string, string, string> CreateKey(int keysize, string plainText) {
        //    CspParameters cspParams = new CspParameters { ProviderType = 24 };

        //    RSACryptoServiceProvider rsaProvider = new RSACryptoServiceProvider(keysize, cspParams);

        //    string publicKey = Convert.ToBase64String(rsaProvider.ExportCspBlob(false));
        //    string publicKey_pem = rsaProvider.ToXmlString(false);

        //    string privateKey = Convert.ToBase64String(rsaProvider.ExportCspBlob(true));
        //    string privateKey_pem = rsaProvider.ToXmlString(true);

        //    RSACryptoServiceProvider rsaProvider1 = new RSACryptoServiceProvider(cspParams);

        //    rsaProvider1.ImportCspBlob(Convert.FromBase64String(publicKey));

        //    byte[] plainBytes = Encoding.UTF8.GetBytes(plainText);
        //    byte[] encryptedBytes = rsaProvider1.Encrypt(plainBytes, false);

        //    string pw = Convert.ToBase64String(encryptedBytes);

        //    byte[] encryptedBytes2 = Convert.FromBase64String(pw);
        //    rsaProvider1.ImportCspBlob(Convert.FromBase64String(privateKey));

        //    byte[] plainBytes2 = rsaProvider1.Decrypt(encryptedBytes2, false);

        //    string plainText2 = Encoding.UTF8.GetString(plainBytes, 0, plainBytes.Length);


        //    return new Tuple<string, string, string, string, string, string>(privateKey, privateKey_pem, publicKey, publicKey_pem, pw, plainText2);
        //}

        //[HttpPost]
        //public string encrypt(string plainText, string plainText2) {

        //    return Share.Helper.API_Cryptography.Encrypt(__publickey_SCService, plainText) + "             " + Share.Helper.API_Cryptography.Encrypt(__publickey_SCService, plainText2);
        //}

        //[HttpPost]
        //public string decrypt([FromBody]string encryptText) {
        //    if (encryptText is null) {
        //        return "";
        //    }
        //    return Share.Helper.API_Cryptography.Decrypt(__privatekey_SCService, encryptText);
        //}

        #endregion

        //------------------------------------------------------------------------------------------------------------------------------------------------------------
        /// <summary>
        /// 1.1 Set Request ID
        /// Pass by url
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [HttpPost]
        public SC_SetRequestID SetRequestID(string pData) {
            SC_SetRequestID _rtn = new SC_SetRequestID();

            try {
                SetRequest _rp = JsonConvert.DeserializeObject<SetRequest>(pData);

                var _r = SetRequestID(pData, _rp);

                _rtn.RequestID = _r.RequestID;
                _rtn.verify_digits = _r.verify_digits;
                _rtn.wMsgNo = _r.wMsgNo;
                _rtn.wSuccess = _r.wSuccess;
                _rtn.wMsg = _r.wMsg;


            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        /// <summary>
        /// 1.1B Set Request ID
        /// Pass by body
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [HttpPost]
        public SC_SetRequestIDV2 SetRequestIDV2(SetRequest pData) {
            SC_SetRequestIDV2 _rtn = new SC_SetRequestIDV2();

            try {

                var _r = SetRequestID("", pData);

                _rtn.RequestID = _r.RequestID;
                _rtn.verify_digits = _r.verify_digits;
                _rtn.wMsgNo = _r.wMsgNo;
                _rtn.wSuccess = _r.wSuccess;
                _rtn.wMsg = _r.wMsg;

                string sctokenstr = "{\"requestId\":\"" + _r.RequestID + "\" , "
                                    + "\"ss\":\"" + _r.sys_source + "\" , "
                                    + "\"sst\":\"" + _r.sys_source_theme + "\" , "
                                    + "\"sf\":\"" + _r.sys_function + "\" , "
                                    + "\"agent\":\"" + _r.agentcodein + "\" , "
                                    + "\"vd\":\"" + _r.verify_digits + "\" , "
                                    + "\"dc\":\"" + _r.dial_code + "\" , "
                                    + "\"phn\":\"" + _r.phone_no + "\" , "
                                    + "\"curr\":\"" + _r.curr_code + "\" , "
                                    + "\"amt\":\"" + _r.amount + "\""
                                    + "}";
                _rtn.sctoken = _rtn.wSuccess ? Share.Helper.API_Cryptography.Encrypt(__publickey_SCService, sctokenstr) : "";

                try {
                    int? _tmpErrCode = 0;
                    string _tmpErrMsg = "";


                    List<SetApiAuthLogResult> _log = _webApiInfo.SetApiAuthLog(_rtn.RequestID, "SETREQUESTIDV2", JsonConvert.SerializeObject(_rtn), ref _tmpErrCode, ref _tmpErrMsg);
                } catch (Exception) {
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        private SC_SetRequestID_Dtl SetRequestID(string pData, SetRequest _rp) {

            if (string.IsNullOrEmpty(pData)) {
                pData = JsonConvert.SerializeObject(_rp);
            }

            SC_SetRequestID_Dtl _rtn = new SC_SetRequestID_Dtl();
            string _sys_source_theme = "";
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.license_key)) {
                        _rtn.wMsgNo = 20000001;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: license_key; ";
                        _isValid = false;
                    } else if (string.IsNullOrEmpty(_rp.sys_source)) {
                        _rtn.wMsgNo = 20000002;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: sys_source ";
                        _isValid = false;
                    } else if (string.IsNullOrEmpty(_rp.sys_function)) {
                        _rtn.wMsgNo = 20000003;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: sys_function ";
                        _isValid = false;
                    //} else if (new string[] { "BTM", "SUNPOS"}.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {  
                    } else if (new string[] { "ROLLSMARY", "SUNPOS" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") { 
                        string[] tokenParams;
                        string token = _rp.BTM_SubmitExpense_Data[0].token;

                        try {
                            tokenParams = Func.DecryptAgentQRCode(token);

                            if (Convert.ToDateTime(tokenParams[3]).AddMinutes(5) < DateTime.UtcNow.AddHours(8)) {
                                _rtn.wMsgNo = 20000007;
                                _rtn.wSuccess = false;
                                _rtn.wMsg += "The QR code is expired.";
                                _isValid = false;
                            }
                        } catch (Exception _ex) {

                            _rtn.wMsgNo = 20000007;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "The QR code is incorrect.";
                            _isValid = false;

                            //AcsUtils.WriteEvtLog("QR_EXPENSE", "SC_API.QR_EXPENSE", new Exception(), "The QR code is incorrect.    " + token);
                        }


                    } else if (!(_rp.sys_source == "TG" && (_rp.sys_function == "SETEXPTRANSFER" || _rp.sys_function == "SETEXPTRANSFER_V2"))
                        && !(_rp.sys_source == "SUN" && new string[] { "SETTRANSFERCENTRE", "SETIVR", "SETCREDIT", "SET_NOTIFY_DATE", "SET_DNAGENT_PROFILE", "SET_OVERDUE_APPROVAL",
                            "SET_DNAGENT_DEFAULT_SET", "SET_AGENT_CALL_PERIOD", "SET_AGENT_CUST_CREDIT", "SETAUTH", "SET_AUTH_ACCESS",
                            "SET_AGENT_AUTH", "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION",
                            "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE", "SET_AG_BPLAYRATIO", "SET_AG_BPLAYRATIO_COMP", "SET_AG_SELF_CONDITIONSET",
                            "SET_AG_DOWN_CONDITIONSET", "SET_AG_HOLD_CHIP_TRAN", "SET_AG_CANCEL_HOLD_CHIP_TRAN", "SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET",
                            "RESERVATION_IVR"
                        }.Contains(_rp.sys_function))
                        && !(_rp.sys_source == "SUNTRIP" && new string[] { "SYNC_EXPENSE", "SYNC_EXPENSE_V2", "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH" }.Contains(_rp.sys_function))
                        && !(_rp.sys_source == "PITPAD" && _rp.sys_function == "IVR_PARTIAL")
                        //&& !(new string[] { "BTM", "SUNPOS" ,  "ROLLSMARY"}.Contains(_rp.sys_source)  && _rp.sys_function == "QR_EXPENSE")
                        && !(new string[] { "ROLLSMARY", "SUNPOS" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE")
                        ) {
                        _rtn.wMsgNo = 20000004;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Parameter: sys_source and sys_function not match";
                        _isValid = false;
                    } else if (_rp.sys_source != "PITPAD"
                        && !(_rp.sys_source == "SUN" && new string[] { "SETCREDIT", "SET_NOTIFY_DATE", "SET_DNAGENT_PROFILE", "SET_OVERDUE_APPROVAL", "SET_DNAGENT_DEFAULT_SET", "SET_AGENT_CALL_PERIOD", "SET_AGENT_CUST_CREDIT", "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH", "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION", "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE", "SET_AG_BPLAYRATIO", "SET_AG_BPLAYRATIO_COMP", "SET_AG_SELF_CONDITIONSET", "SET_AG_DOWN_CONDITIONSET", "SET_AG_HOLD_CHIP_TRAN", "SET_AG_CANCEL_HOLD_CHIP_TRAN", "SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET", "RESERVATION_IVR" }.Contains(_rp.sys_function))
                        && !(_rp.sys_source == "SUNTRIP" && new string[] { "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH" }.Contains(_rp.sys_function))
                        && _rp.TG_SetExpTransfer_Data.Count == 0
                        && _rp.SUN_SetTransferCentre_Data.Count == 0
                        && _rp.SUN_SetIVR_Data.Count == 0
                        && _rp.SunTrip_SyncExpense_Data.Count == 0
                        && _rp.BTM_SubmitExpense_Data.Count == 0) {
                        _rtn.wMsgNo = 20000005;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "No Record to update; ";
                        _isValid = false;
                    } else if (string.IsNullOrEmpty(_rp.guid)) {
                        _rtn.wMsgNo = 20000006;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: guid ";
                        _isValid = false;
                    } else if (_rp.sys_function == "SET_AGENT_AUTH") {
                        SetAgentAuth_Data _saad = new SetAgentAuth_Data();
                        _saad = _rp.SetAgentAuth_Data.FirstOrDefault();
                        //if (string.IsNullOrEmpty(_saad.pAuthIdentity)) {
                        //    _rtn.wMsgNo = 999;
                        //    _rtn.wSuccess = false;
                        //    _rtn.wMsg += "AuthIdentity cannot be null.";
                        //    _isValid = false;
                        //} else 
                        if (_saad.Lst == null) {
                            _rtn.wMsgNo = 999;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "AgentAuthAceessRight List cannot be null.";
                            _isValid = false;
                        } else if (_saad.pSex == '\0') {
                            _saad.pSex = char.MinValue;
                            //_rtn.wMsgNo = 999;
                            //_rtn.wSuccess = false;
                            //_rtn.wMsg += "Sex cannot be null.";
                            //_isValid = false;
                        }
                    } else if (_rp.sys_function == "SYNC_EXPENSE_V2") {
                        if (_rp.SunTrip_SyncExpense_Data.Any(d => !string.IsNullOrEmpty(d.currCode) && !Enum.GetNames(typeof(EXP_CURRCODE)).Contains(d.currCode))) {
                            _rtn.wMsgNo = 20000021;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += string.Format("Invalid currCode. The supported currCode(s): {0}.", string.Join(", ", Enum.GetNames(typeof(EXP_CURRCODE))));
                            _isValid = false;
                        }
                    }
                }

                if (_isValid) {

                    SC_GetAgentIVRResult _ivr = _webApiInfo.SC_GetAgentIVR(string.IsNullOrEmpty(_rp.agentcodein_auth) ? _rp.agentcodein : _rp.agentcodein_auth);


                    //Add verify_digits
                    if ((_rp.sys_source == "SUN" && new string[] { "SETTRANSFERCENTRE", "SETCREDIT", "SET_NOTIFY_DATE", "SET_DNAGENT_PROFILE", "SET_OVERDUE_APPROVAL", "SET_DNAGENT_DEFAULT_SET", "SET_AGENT_CALL_PERIOD", "SET_AGENT_CUST_CREDIT", "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH", "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION", "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE", "SET_AG_BPLAYRATIO", "SET_AG_BPLAYRATIO_COMP", "SET_AG_SELF_CONDITIONSET", "SET_AG_DOWN_CONDITIONSET", "SET_AG_HOLD_CHIP_TRAN", "SET_AG_CANCEL_HOLD_CHIP_TRAN", "SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET", "RESERVATION_IVR" }.Contains(_rp.sys_function)) ||
                            (_rp.sys_source == "SUNTRIP" && new string[] { "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH" }.Contains(_rp.sys_function)) ||
                            //(new string[] { "BTM", "SUNPOS" }.Contains(_rp.sys_source) && new string[] { "QR_EXPENSE" }.Contains(_rp.sys_function))) {
                            (new string[] {  "ROLLSMARY"," SUNPOS" }.Contains(_rp.sys_source) && new string[] { "QR_EXPENSE" }.Contains(_rp.sys_function))) {
                        if (_ivr != null) {
                            if (!string.IsNullOrEmpty(_ivr.wIVRPwd)) {
                                _rp.verify_digits = Share.Global.Func.GetVerifyDigits(_ivr.wIVRPwd, 4, IVRType.CHECKING_PWD);
                            } else {
                                _rtn.wMsgNo = 20000009;
                                _rtn.wSuccess = false;
                                _rtn.wMsg += "Agent has not ivr password";
                                _isValid = false;
                                return _rtn;
                            }
                        } else {
                            _rtn.wMsgNo = 20000010;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Agent not found";
                            _isValid = false;
                            return _rtn;
                        }

                        pData = JsonConvert.SerializeObject(_rp);
                        //pData = pData.Replace("\"sys_function\":\"" + _rp.sys_function + "\",", "\"sys_function\":\"" + _rp.sys_function + "\", \"verify_digits\":\"" + _rp.verify_digits + "\",");
                    }

                    //如果TOKEN 綁定個個REQUEST ID 未用過先可以GET 新REQUEST ID
                    //if (new string[] { "BTM", "SUNPOS" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
                    if (new string[] { "ROLLSMARY", "SUNPOS" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
                        try {
                            string pToken = _rp.BTM_SubmitExpense_Data[0].token;
                            string[] tokenParams;
                            tokenParams = Func.DecryptAgentQRCode(pToken);
                            _sys_source_theme = tokenParams[6];

                            SC_GetQRCodeRequestResult _qrCodeResult = _webApiInfo.SC_GetQRCodeRequest(Convert.ToDateTime(tokenParams[3]).ToString("yyyyMMddHHmmssfffffff"), 'Y');
                            if (_qrCodeResult == null || _qrCodeResult.wRequestId != 0) {
                                _rtn.wMsgNo = 20000007;
                                _rtn.wSuccess = false;
                                _rtn.wMsg += "The QR code is expired.";
                                _isValid = false;
                                return _rtn;
                            }
                        } catch (Exception) {
                            _rtn.wMsgNo = 20000007;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "The QR code is expired.";
                            _isValid = false;
                            return _rtn;
                        }

                    }


                    List<SC_SetRequestIDResult> _resultLst = _webApiInfo.SC_SetRequestID(pData, _rp.license_key, _rp.sys_source, _rp.sys_function, _rp.agentcodein, _rp.agentcodein_auth, _rp.guid, ref __errNo, ref __errMsg);

                    if (__errNo != 0) {
                        _rtn.wMsgNo = __errNo ?? 999;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += __errMsg;
                        _isValid = false;
                        return _rtn;
                    } else {
                        //SMS_ONETIME_PW
                        SetTransferSMSRt _smsRt = new SetTransferSMSRt() {
                            pTelNo = "+" + _rp.dial_code + "-" + _rp.tel,
                            pAgentCodeIn = _rp.agentcodein,
                            pResult = _resultLst.FirstOrDefault().wOneTimePassword,
                            pSMSType = SMSTemplateType.SMS_ONETIME_PW,
                            pRowID = _resultLst.FirstOrDefault().wRequestID,
                            pCompNo = 95
                        };

                        string _smsResultMsg = "";
                        if (!(_rp.sys_source == "TG" && _rp.sys_function == "SETEXPTRANSFER_V2")
                        && !(_rp.sys_source == "SUN" && new string[] { "SETCREDIT", "SET_NOTIFY_DATE", "SET_DNAGENT_PROFILE", "SET_OVERDUE_APPROVAL", "SET_DNAGENT_DEFAULT_SET", "SET_AGENT_CALL_PERIOD", "SET_AGENT_CUST_CREDIT" ,
                         "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION", "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE","SET_AG_BPLAYRATIO","SET_AG_BPLAYRATIO_COMP",
                         "SET_AG_SELF_CONDITIONSET","SET_AG_DOWN_CONDITIONSET","SET_AG_HOLD_CHIP_TRAN","SET_AG_CANCEL_HOLD_CHIP_TRAN", "SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET"}.Contains(_rp.sys_function))
                        && !(_rp.sys_source == "SUNTRIP" && new string[] { "SYNC_EXPENSE_V2" }.Contains(_rp.sys_function))
                        && !(_rp.sys_source == "PITPAD" && _rp.sys_function == "IVR_PARTIAL")
                        //&& !(new string[] { "BTM", "SUNPOS" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE")
                         && !(new string[] { "ROLLSMARY", "SUNPOS" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE")
                        ) {
                            //_smsInfo.SetTransferSMS(_smsRt, ref _smsResultMsg);
                            if (_rp.dial_code == "86")
                                _smsResultMsg = _smsInfo.SetOneTimePassword(_rp.dial_code, _rp.tel, _rp.agentcodein, _resultLst.FirstOrDefault().wOneTimePassword, _resultLst.FirstOrDefault().wRequestID);
                            else
                                _smsInfo.SetTransferSMS(_smsRt, ref _smsResultMsg);
                        } else {
                            _smsResultMsg = "OK";
                        }

                        SC_SetRequestIDResult _rec = _resultLst.FirstOrDefault();
                        _rtn.RequestID = _rec.wRequestID;
                        _rtn.verify_digits = _rp.verify_digits;
                        _rtn.wMsgNo = _smsResultMsg == "OK" ? 0 : 999;
                        _rtn.wSuccess = _smsResultMsg == "OK" ? true : false;
                        _rtn.wMsg = _smsResultMsg == "OK" ? "Success" : _smsResultMsg;
                        _rtn.sys_source = _rp.sys_source;
                        _rtn.sys_source_theme = _rp.sys_source;
                        _rtn.sys_function = _rp.sys_function;
                        _rtn.agentcodein = _rp.agentcodein;
                        _rtn.agentcname = _ivr.wCName;
                        _rtn.agentcode = _ivr.wAgentCode;

                        switch (_rp.sys_function) {
                            case "QR_EXPENSE":
                                _rtn.curr_code = _rp.BTM_SubmitExpense_Data.FirstOrDefault().currency;
                                _rtn.amount = _rp.BTM_SubmitExpense_Data.Sum(btmData => btmData.amount);
                                _rtn.sys_source_theme = _sys_source_theme;
                                break;
                            case "SYNC_EXPENSE_V2":
                                var _comp = _webApiInfo.GetCompany_ByCompNo(_rp.SunTrip_SyncExpense_Data.FirstOrDefault().compNo, ref __errMsg).FirstOrDefault();
                                _rtn.curr_code = _comp.wCurrCode;
                                _rtn.amount = _rp.SunTrip_SyncExpense_Data.Sum(syncExpenseData => syncExpenseData.expenseAmount);
                                break;
                            case "SETEXPTRANSFER":
                            case "SETEXPTRANSFER_V2":
                                _rtn.curr_code = _rp.TG_SetExpTransfer_Data.FirstOrDefault().wCurrCode;
                                _rtn.dial_code = _rp.dial_code;
                                _rtn.phone_no = _rp.tel;
                                _rtn.amount = _rp.TG_SetExpTransfer_Data.Sum(setExpTransferData => setExpTransferData.wAmount);
                                break;
                            case "SETAUTH":
                                _rtn.dial_code = _rp.dial_code;
                                _rtn.phone_no = _rp.tel;
                                break;
                            default:
                                break;
                        }

                        //if (new string[] { "BTM" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
                        if (new string[] { "ROLLSMARY" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
                            ////call SUN api 

                            string pToken = _rp.BTM_SubmitExpense_Data[0].token;
                            string[] tokenParams;
                            tokenParams = Func.DecryptAgentQRCode(pToken);
                            string pDeviceId = tokenParams[5];


                            string _RequestAppsExpense_url = _webApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "SUN_WALLET_URL" }, ref __errMsg).Select(s => s.wValue).FirstOrDefault();
                            _RequestAppsExpense_url = _RequestAppsExpense_url + "/btmPosQrSCan/requestExpense";

                            Dictionary<string, string> _dict = new Dictionary<string, string>();

                            string sctokenstr = "{\"requestId\":\"" + _rtn.RequestID + "\" , "
                                + "\"ss\":\"" + _rtn.sys_source + "\" , "
                                + "\"sst\":\"" + _rtn.sys_source_theme + "\" , "
                                + "\"sf\":\"" + _rtn.sys_function + "\" , "
                                + "\"agent\":\"" + _rtn.agentcodein + "\" , "
                                + "\"vd\":\"" + _rtn.verify_digits + "\" , "
                                + "\"dc\":\"" + _rtn.dial_code + "\" , "
                                + "\"phn\":\"" + _rtn.phone_no + "\" , "
                                + "\"curr\":\"" + _rtn.curr_code + "\" , "
                                + "\"amt\":\"" + _rtn.amount + "\""
                                + "}";
                            string sctoken = _rtn.wSuccess ? Share.Helper.API_Cryptography.Encrypt(__publickey_SCService, sctokenstr) : "";

                            _dict.Add("agent_codein", _rtn.agentcodein);
                            _dict.Add("request_id", _rec.wRequestID.ToString());
                            _dict.Add("device_id", pDeviceId);
                            _dict.Add("token", sctoken);

                            string _res = Utils.PostDataToRESTSimple(_RequestAppsExpense_url, Utils.CreateFormattedPostRequest2(_dict), "JSON2");
                            string _postData = Utils.CreateFormattedPostRequest(_dict);

                            _webApiInfo.SetPostrUrlLog("BTM_QRCODE_REQUEST", _RequestAppsExpense_url, _postData, _res, _rec.wRequestID);


                            _webApiInfo.SetQRCodeToken(_rp.agentcodein, Convert.ToDateTime(tokenParams[3]).ToString("yyyyMMddHHmmssfffffff"), _rec.wRequestID, ref __errNo, ref __errMsg);
                        }

                        if (new string[] { "SUNPOS" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
                            string pToken = _rp.BTM_SubmitExpense_Data[0].token;
                            string[] tokenParams;
                            tokenParams = Func.DecryptAgentQRCode(pToken);
                            string pDeviceId = tokenParams[5];

                            _webApiInfo.SetQRCodeToken(_rp.agentcodein, Convert.ToDateTime(tokenParams[3]).ToString("yyyyMMddHHmmssfffffff"), _rec.wRequestID, ref __errNo, ref __errMsg);
                        }
                    }

                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }


        //------------------------------------------------------------------------------------------------------------------------------------------------------------

        /// <summary>
        /// 1.2 Set SC  Verify All Type of Password (One Time and IVR password)
        /// pass by url
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [HttpPost]
        public SC_SetVerifyAllPass SetVerifyAllPass(string pData) {
            SC_SetVerifyAllPass _rtn = new SC_SetVerifyAllPass();

            try {

                SetVerifyAllPassLst _rp = JsonConvert.DeserializeObject<SetVerifyAllPassLst>(pData);

                _rtn = SetVerifyAllPass(pData, _rp);

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        /// <summary>
        /// 1.2b Set SC  Verify All Type of Password (One Time and IVR password)
        /// pass by body
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public SC_SetVerifyAllPass SetVerifyAllPassV2(SetVerifyAllPassLst pData) {
            SC_SetVerifyAllPass _rtn = new SC_SetVerifyAllPass();

            try {
                _rtn = SetVerifyAllPass("", pData);

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        private SC_SetVerifyAllPass SetVerifyAllPass(string pData, SetVerifyAllPassLst _rp) {
            SC_SetVerifyAllPass _rtn = new SC_SetVerifyAllPass();

            if (string.IsNullOrEmpty(pData)) {
                pData = JsonConvert.SerializeObject(_rp);
            }

            //App IVR parameters------
            string _systemCode = "";
            string _actionName = "";
            string _guid = "";
            string _partialDigitStr = "";
            string _appIVR = "";
            string _appIVRNew = "";
            int _appIVRRtnCode = -1;
            string _appIVRRtnMessage = "";
            string _newAgentCodeIn = string.Empty;
            //------------------------

            bool _IsPARTIAL_IVR = false;
            string _IVRPassword_PARTIAL = string.Empty;
            string _IVRPassword = string.Empty;
            string _IVRPasswordNew = string.Empty;
            string _OneTimePassword = string.Empty;

            bool _CheckOTP = true;



            bool _isValid = true;
            try {
                //SetVerifyAllPassLst _rp = JsonConvert.DeserializeObject<SetVerifyAllPassLst>(pData);


                #region checking parameters

                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.license_key)) {
                        _rtn.wMsgNo = 20000001;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: license_key; ";
                        _isValid = false;
                        //} else if (string.IsNullOrEmpty(_rp.sys_source)) {
                        //    _rtn.wMsgNo = 20000002;
                        //    _rtn.wSuccess = false;
                        //    _rtn.wMsg += "Missing parameter: sys_source ";
                        //    _isValid = false;
                        //} else if (string.IsNullOrEmpty(_rp.sys_function)) {
                        //    _rtn.wMsgNo = 20000003;
                        //    _rtn.wSuccess = false;
                        //    _rtn.wMsg += "Missing parameter: sys_function ";
                        //    _isValid = false;
                        //} else if ((_rp.sys_source != "TG" && _rp.sys_function != "CHECKING") || (_rp.sys_source != "SUN" && _rp.sys_function != "CHECKING")) {
                        //    _rtn.wMsgNo = 20000004;
                        //    _rtn.wSuccess = false;
                        //    _rtn.wMsg += "Parameter: sys_source and sys_function not match";
                        //    _isValid = false;
                    } else if (_rp.wRequestID <= 0) {
                        _rtn.wMsgNo = 20000007;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: wRequestID ";
                        _isValid = false;
                    }
                }

                #endregion

                SC_GetRequestResult _request = _webApiInfo.SC_GetRequest(_rp.wRequestID);

                Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.DbLang.wSalt;

                if (_request == null) {
                    _rtn.wMsgNo = 20000011;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "RequestID Not Found";
                    _isValid = false;
                }

                if (_request != null) {
                    SetRequest _requestQueryData = JsonConvert.DeserializeObject<SetRequest>(_request.wQueryStr);

                    if (_requestQueryData != null) {
                        _actionName = _requestQueryData.sys_function;
                        _systemCode = _requestQueryData.sys_source;
                        _guid = _requestQueryData.guid;

                        //if (_systemCode == "IPAD3BO") {
                        //    if (!string.IsNullOrEmpty(_rp.wIVRPassword)) {
                        //        _rp.wIVRPassword = System.Web.HttpUtility.UrlDecode(_rp.wIVRPassword);
                        //    }
                        //    if (!string.IsNullOrEmpty(_rp.wIVRPasswordNew)) {
                        //        _rp.wIVRPasswordNew = System.Web.HttpUtility.UrlDecode(_rp.wIVRPasswordNew);
                        //    }
                        //}

                        if (_systemCode == "IPAD3BO" && new string[] { "IVR_CHANGE", "IVR_RESET" }.Contains(_actionName)) {
                            //--Special Handle IPAD3BO-IVR_CHANGE
                            try {
                                _rp.wIVRPassword = Share.Helper.API_Cryptography.Encrypt(__publickey_IPAD3BO, _symCrpt.Decrypt(_request.wIVRPwd));
                            } catch (Exception) {
                                _rp.wIVRPassword = "";
                            }
                        } else if (_systemCode == "SUN" && new string[] { "IVR_RESET" }.Contains(_actionName)) {

                            _rp.wIVRPassword = Share.Helper.API_Cryptography.Encrypt(__publickey_SUN, _symCrpt.Decrypt(_request.wIVRPwd));

                        } else if (string.IsNullOrEmpty(_rp.wOneTimePassword) && new string[] { "TG", "SUN", "SUNTRIP", "BTM", "SUNPOS", "ROLLSMARY" }.Contains(_systemCode)
                            && !new string[] { "SYNC_EXPENSE_V2", "SETEXPTRANSFER_V2", "QR_EXPENSE", "SETCREDIT", "SET_NOTIFY_DATE", "SET_DNAGENT_PROFILE", "SET_OVERDUE_APPROVAL", "SET_DNAGENT_DEFAULT_SET", "SET_AGENT_CALL_PERIOD", "SET_AGENT_CUST_CREDIT",
                             "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION", "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE","SET_AG_BPLAYRATIO","SET_AG_BPLAYRATIO_COMP","SET_AG_SELF_CONDITIONSET","SET_AG_DOWN_CONDITIONSET","SET_AG_HOLD_CHIP_TRAN","SET_AG_CANCEL_HOLD_CHIP_TRAN", "SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET"}.Contains(_actionName)) {
                            _rtn.wMsgNo = 20000008;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Missing parameter: wOneTimePassword ";
                            _isValid = false;
                        } else if (string.IsNullOrEmpty(_rp.wIVRPassword) && new string[] { "IPAD3BO", "SUN", "PITPAD" }.Contains(_systemCode)) {
                            _rtn.wMsgNo = 11;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Missing parameter: wIVRPassword ";
                            _isValid = false;
                        } else if (string.IsNullOrEmpty(_rp.wIVRPassword) && new string[] { "SUNTRIP" }.Contains(_systemCode) && !new string[] { "SYNC_EXPENSE_V2" }.Contains(_actionName)) {
                            _rtn.wMsgNo = 11;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Missing parameter: wIVRPassword ";
                            _isValid = false;
                        } else if (_rp.sys_function == "SYNC_EXPENSE_V2") {
                            if (_requestQueryData.SunTrip_SyncExpense_Data.Any(d => !string.IsNullOrEmpty(d.currCode) && !Enum.GetNames(typeof(EXP_CURRCODE)).Contains(d.currCode))) {
                                _rtn.wMsgNo = 20000021;
                                _rtn.wSuccess = false;
                                _rtn.wMsg += string.Format("Invalid currCode. The supported currCode(s): {0}.", string.Join(", ", Enum.GetNames(typeof(EXP_CURRCODE))));
                                _isValid = false;
                            }
                        }

                        if (new string[] { "ROLLSMARY", "SUNPOS" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
                        //if (new string[] { "BTM", "SUNPOS" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
                            //Check eQRCodeToken wGuid & wRequestId is correct ?
                            try {
                                string[] tokenParams;
                                string token = _requestQueryData.BTM_SubmitExpense_Data.FirstOrDefault().token;
                                tokenParams = Func.DecryptAgentQRCode(token);

                                SC_GetQRCodeRequestResult _qrCodeResult = _webApiInfo.SC_GetQRCodeRequest(Convert.ToDateTime(tokenParams[3]).ToString("yyyyMMddHHmmssfffffff"), 'N');
                                if (_qrCodeResult == null || (_qrCodeResult.wRequestId != 0 && _qrCodeResult.wRequestId != _rp.wRequestID)) {
                                    _rtn.wMsgNo = 10016004;
                                    _rtn.wSuccess = false;
                                    _rtn.wMsg = "RequestID Fail";
                                    _isValid = false;
                                }
                            } catch (Exception) {
                                _rtn.wMsgNo = 10016004;
                                _rtn.wSuccess = false;
                                _rtn.wMsg = "RequestID Fail";
                                _isValid = false;
                            }

                        }

                    }


                }


                #region decrypt Pw

                if (_isValid) {
                    SetRequest _requestData_CheckIVR = JsonConvert.DeserializeObject<SetRequest>(_request.wQueryStr);

                    string _privatekey = string.Empty;

                    switch (_systemCode) {
                        case "SUN":
                            _privatekey = __privatekey_SUN;
                            if (new string[] { "SETCREDIT", "SET_NOTIFY_DATE", "SET_DNAGENT_PROFILE", "SET_OVERDUE_APPROVAL", "SET_DNAGENT_DEFAULT_SET", "SET_AGENT_CALL_PERIOD", "SET_AGENT_CUST_CREDIT",
                            "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION", "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE","SET_AG_BPLAYRATIO","SET_AG_BPLAYRATIO_COMP","SET_AG_SELF_CONDITIONSET","SET_AG_DOWN_CONDITIONSET","SET_AG_HOLD_CHIP_TRAN","SET_AG_CANCEL_HOLD_CHIP_TRAN","SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET" }.Contains(_actionName)) {
                                _CheckOTP = false;
                            }
                            break;
                        case "TG":
                            _privatekey = __privatekey_SC;
                            if (new string[] { "SETEXPTRANSFER_V2" }.Contains(_actionName)) {
                                _CheckOTP = false;
                            }
                            break;
                        case "IPAD3BO":
                            _privatekey = __privatekey_IPAD3BO;
                            _CheckOTP = false;
                            break;
                        case "SUNTRIP":
                            _privatekey = __privateKey_SUNTRIP;
                            _IsPARTIAL_IVR = false;
                            if (new string[] { "SYNC_EXPENSE_V2" }.Contains(_actionName)) {
                                _CheckOTP = false;
                            }
                            break;
                        case "PITPAD":
                            _privatekey = __privatekey_PIT;
                            _CheckOTP = false;
                            break;
                        case "ROLLSMARY":
                        case "BTM":
                        case "SUNPOS":
                            _privatekey = __privatekey_BTM;
                            _CheckOTP = false;
                            if (new string[] { "QR_EXPENSE" }.Contains(_actionName)) {
                                _CheckOTP = false;
                            }
                            break;
                        default:
                            break;
                    }

                    //Convert Password
                    try {

                        if (!string.IsNullOrEmpty(_requestData_CheckIVR.verify_digits)) {
                            _partialDigitStr = _requestData_CheckIVR.verify_digits;
                            _IsPARTIAL_IVR = true;
                            if (string.IsNullOrEmpty(_rp.wIVRPassword)) {
                                _IVRPassword_PARTIAL = "";
                            } else {
                                _IVRPassword_PARTIAL = Share.Helper.API_Cryptography.Decrypt(_privatekey, _rp.wIVRPassword);
                            }

                            _appIVR = _IVRPassword_PARTIAL;

                            bool _partial_pass = true;
                            int _partial_index = 0;
                            foreach (string item in _requestData_CheckIVR.verify_digits.Split('-')) {
                                if (_IVRPassword_PARTIAL.Substring(_partial_index, 1) != _symCrpt.Decrypt(_request.wIVRPwd).Substring(int.Parse(item) - 1, 1)) {
                                    _partial_pass = false;
                                }
                                _partial_index = _partial_index + 1;
                            }

                            _IVRPassword_PARTIAL = _symCrpt.Encrypt(_IVRPassword_PARTIAL);

                            if (_partial_pass) {
                                _IVRPassword = _request.wIVRPwd;
                            } else {
                                //pass it to SC_SetVerifyAllPass and mark it to fail.
                                _IVRPassword = _IVRPassword_PARTIAL;
                            }

                        }

                        if (_CheckOTP) {
                            _OneTimePassword = Share.Helper.API_Cryptography.Decrypt(_privatekey, _rp.wOneTimePassword);
                        }

                        if (!_IsPARTIAL_IVR) {
                            if (string.IsNullOrEmpty(_rp.wIVRPassword)) {
                                _IVRPassword = "";
                            } else {
                                _IVRPassword = _symCrpt.Encrypt(Share.Helper.API_Cryptography.Decrypt(_privatekey, _rp.wIVRPassword));
                            }
                        }

                        if (string.IsNullOrEmpty(_rp.wIVRPasswordNew)) {
                            _IVRPasswordNew = "";
                        } else {
                            _IVRPasswordNew = _symCrpt.Encrypt(Share.Helper.API_Cryptography.Decrypt(_privatekey, _rp.wIVRPasswordNew));
                            _appIVRNew = Share.Helper.API_Cryptography.Decrypt(_privatekey, _rp.wIVRPasswordNew);
                        }

                    } catch (Exception ex) {

                        __errNo = 20000013;
                        __errMsg = "Fail to decrypt";

                        _rtn.wStatus = "FAIL";
                        _rtn.wStatusMsg = "FAIL";
                        _rtn.wMsgNo = __errNo ?? 999;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += __errMsg;
                        _isValid = false;

                    }



                }

                #endregion


                //-------------------------------------------------------------------------------------------------------------------------------------------------
                int? _SC_GetTelErrCode = 0;
                string _SC_GetTelErrMsg = "";
                int? _apiDone_ErrCode = 0;
                string _apiDone_ErrMsg = "";

                if (_isValid) {

                    XElement _sXML = null;
                    string _sXMLStr = "";

                    List<SC_SetVerifyAllPassResult> _resultLst = _webApiInfo.SC_SetVerifyAllPass(pData, _rp.license_key, _systemCode, _rp.wRequestID, _OneTimePassword, _IVRPassword, ref __errNo, ref __errMsg);

                    if (__errNo != 0) {
                        SC_SetVerifyAllPassResult _rec = _resultLst.FirstOrDefault();
                        _rtn.wStatus = "FAIL";
                        _rtn.wStatusMsg = "FAIL";
                        _rtn.wMsgNo = __errNo ?? 999;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += __errMsg;
                        _isValid = false;

                        switch (_rtn.wMsgNo) {
                            case 9999:
                            case 999:
                                _rtn.wMsg = "RequestID Fail";
                                _rtn.wMsgNo = 10016004;
                                break;
                        }

                        SC_GetTelRequestResult _tr = _webApiInfo.SC_GetTelRequest(_guid, ref _SC_GetTelErrCode, ref _SC_GetTelErrMsg);

                        if (_SC_GetTelErrCode == 0 && _tr != null) {
                            UpdateStatusModel _model = new UpdateStatusModel() {
                                guid = _guid,
                                type = "CISCO",
                                tel_ext = _tr.wTelExt_In,
                                datetime = DateTime.Now,
                                status = __errNo == 9999 ? "1000" : "1200"

                            };

                            switch (__errNo) {
                                case 10016009:
                                case 10016011:
                                    _model.status = "0006";
                                    break;
                                case 99999: // IVR Fail 3 Times.
                                    _rtn.wMsgNo = 10016011;
                                    _model.status = "1000";
                                    break;
                                //9999 ---- Special Handle in SP  ===== 1000 Close Guid | 1200 Keep Going
                                case 9999:
                                    _model.status = "1000";
                                    break;
                                default:
                                    _model.status = "1200";
                                    break;
                            }

                            _webApiInfo.SetPushData_APICall(_model, _tr, _rtn.wMsg);
                        }


                        if (_rp.wNotifyUrl != "" && _rp.wNotifyUrl != null
                            && new int[] { 999
                            ,9999
                            ,10016004
                            ,10016005
                            ,10016006
                            ,10019001
                            ,10019002
                            ,10019003
                            ,10019004
                            }.Contains(__errNo ?? 0)) {

                            try {
                                string _url = _rp.wNotifyUrl;

                                Dictionary<string, string> _dict = new Dictionary<string, string>();

                                _dict.Add("wMachineName", _rtn.wMachineName);
                                _dict.Add("wMsg", _rtn.wMsg);
                                _dict.Add("wMsgNo", _rtn.wMsgNo.ToString());
                                _dict.Add("wRequestID", _rp.wRequestID.ToString());
                                _dict.Add("wStatus", _rtn.wStatus);
                                _dict.Add("wStatusMsg", _rtn.wStatusMsg);
                                _dict.Add("wSuccess", _rtn.wSuccess.ToString().ToLower());
                                string _res = Utils.PostDataToRESTSimple(_url, Utils.CreateFormattedPostRequest2(_dict), "JSON2");
                                string _postData = Utils.CreateFormattedPostRequest(_dict);

                                _webApiInfo.SetPostrUrlLog("NotifyUrl", _url, _postData, _res, _rp.wRequestID);
                            } catch (Exception ex) {

                                string notify_errmsg = "";
                                int? notify_errCode = 0;
                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'L', ex.Message + "  " + pData, ref notify_errCode, ref notify_errmsg);

                            }

                        }

                        return _rtn;
                    } else {
                        //2019-06-21  pBaseJson
                        BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                            TestMode = "",
                            NonceToken = "",
                            LastUpdDT = ""
                        };

                        SC_SetVerifyAllPassResult _rec = _resultLst.FirstOrDefault();
                        SetRequest _requestData = JsonConvert.DeserializeObject<SetRequest>(_rec.wQuery_Src);
                        switch (_requestData.sys_source) {
                            case "TG":
                                switch (_requestData.sys_function) {
                                    case "SETEXPTRANSFER":
                                    case "SETEXPTRANSFER_V2":
                                        #region SETEXPTRANSFER

                                        SetRequest _rc = JsonConvert.DeserializeObject<SetRequest>(_rec.wQuery_Src);

                                        _sXML = null;
                                        _sXMLStr = Transform.ToXML<TG_SetExpTransfer>(_rc.TG_SetExpTransfer_Data).InnerXml;
                                        _sXML = XElement.Parse(_sXMLStr);
                                        List<TG_SetExpTransferResult> _rtnLst = _webApiInfo.TG_SetExpTransfer(_rec.wQuery_Src, _rp.license_key, _sXML, _rec.wRequestID, ref __errNo, ref __errMsg);

                                        if (__errNo != 0) {
                                            _rtn.wStatus = "SetExpTransfer Failed";
                                            _rtn.wStatusMsg = "All Password OK But SetExpTransfer Failed";
                                            _rtn.wMsgNo = __errNo ?? 999;
                                            _rtn.wSuccess = false;
                                            _rtn.wMsg += __errMsg;
                                            _isValid = false;

                                            // Wait for Send Result Status to TG service by its' API

                                            return _rtn;
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Expense Transfered";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            // Wait for Send Result Status to TG service by its' API
                                        }
                                        #endregion
                                        break;
                                }
                                break;
                            case "SUN":
                            CaseSUN:
                                switch (_requestData.sys_function) {
                                    case "SETTRANSFERCENTRE":
                                        #region SETTRANSFERCENTRE

                                        string _SunAppsUpdateBy;
                                        _SunAppsUpdateBy = _webApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "SUNAPP_USER_RID" }, ref __errMsg).Select(s => s.wValue).FirstOrDefault();

                                        if (string.IsNullOrEmpty(_SunAppsUpdateBy)) {
                                            _SunAppsUpdateBy = "100000001";
                                        }

                                        List<SUNAppTransferModel> _fromData = new List<SUNAppTransferModel>();
                                        List<SUNAppTransferModel> _toData = new List<SUNAppTransferModel>();

                                        foreach (var item in _requestData.SUN_SetTransferCentre_Data) {


                                            _fromData.Add(new SUNAppTransferModel() {
                                                wAgentCodeIn = item.wAgentCodeIn,
                                                wAgentCodeIn_Auth = item.wAgentCodeIn_auth,
                                                wCName = item.wCName,
                                                wCName_Auth = string.IsNullOrEmpty(item.wCName_auth) ? item.wCName : item.wCName_auth,
                                                wAmount = item.wAmount,
                                                wCurrCode = item.wCurrCode,
                                                wUpdBy = long.Parse(_SunAppsUpdateBy),
                                                wAuthby = long.Parse(_SunAppsUpdateBy),
                                            });

                                            foreach (var Subitem in item.Sub_Data) {

                                                _toData.Add(new SUNAppTransferModel() {
                                                    wAgentCodeIn = Subitem.wAgentCodeIn,
                                                    wCName = Subitem.wCName,
                                                    wAmount = Subitem.wAmount,
                                                    wCurrCode = Subitem.wCurrCode
                                                });

                                            }
                                        }

                                        List<SUN_SetTransferCentreResult> _transferCentreResultLst = new List<SUN_SetTransferCentreResult>();
                                        List<SMSTransferCentreModel> _transferCentreModel = new List<SMSTransferCentreModel>();

                                        _transferCentreResultLst = _webApiInfo.SUN_SetTransferCentre(new SUN_SetTransferCentreRt() {
                                            pRequestID = _rp.wRequestID,
                                            pLicense_Key = _rp.license_key,
                                            pTransferModel_FM = _fromData,
                                            pTransferModel_TO = _toData
                                        }, ref __errNo, ref __errMsg);

                                        _transferCentreModel = _transferCentreResultLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSTransferCentreModel>()).ToList();

                                        if (__errNo != 0) {
                                            _rtn.wStatus = "SUN_SetTransferCentre Failed";
                                            _rtn.wStatusMsg = "All Password OK But SUN_SetTransferCentre Failed";
                                            _rtn.wMsgNo = __errNo ?? 999;
                                            _rtn.wSuccess = false;
                                            _rtn.wMsg += __errMsg;
                                            _isValid = false;


                                            return _rtn;
                                        } else {
                                            _smsInfo.WebSMSCentre(_transferCentreModel);

                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Transfer Success";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";
                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }

                                        break;
                                    #endregion

                                    case "SETIVR":
                                        #region SETIVR

                                        SetRequest _rc = JsonConvert.DeserializeObject<SetRequest>(_rec.wQuery_Src);

                                        _sXML = null;

                                        foreach (var item in _rc.SUN_SetIVR_Data) {

                                            string _newpw = Share.Helper.API_Cryptography.Decrypt(__privatekey_SC, item.wIVR_New);

                                            item.wIVR_Old = _symCrpt.Encrypt(Share.Helper.API_Cryptography.Decrypt(__privatekey_SC, item.wIVR_Old));
                                            item.wIVR_New = _symCrpt.Encrypt(Share.Helper.API_Cryptography.Decrypt(__privatekey_SC, item.wIVR_New));
                                            item.wIVR_Confirm = _symCrpt.Encrypt(Share.Helper.API_Cryptography.Decrypt(__privatekey_SC, item.wIVR_Confirm));

                                            if (item.wIVR_New != item.wIVR_Confirm) {
                                                __errNo = 20000014;
                                                __errMsg = "New password & Confirm password not match";
                                            }

                                            if (item.wIVR_New == item.wIVR_Old) {
                                                __errNo = 20000015;
                                                __errMsg = "New password can not same as old password";
                                            }

                                            if (!Regex.IsMatch(_newpw, "^[0-9]+$", RegexOptions.Compiled)) {
                                                __errNo = 20000016;
                                                __errMsg = "password only can use number";
                                            }

                                            if (_newpw.Length < 4 || _newpw.Length > 6) {
                                                __errNo = 20000017;
                                                __errMsg = "password length 4-6";
                                            }
                                        }

                                        if (__errNo == 0) {
                                            _sXMLStr = Transform.ToXML<SUN_SetIVR_Data>(_rc.SUN_SetIVR_Data).InnerXml;
                                            _sXML = XElement.Parse(_sXMLStr);
                                            List<SUN_SetIVRResult> _rtnLst = _webApiInfo.SUN_SetIVR(_rec.wQuery_Src, _rp.license_key, _sXML, _rec.wRequestID, ref __errNo, ref __errMsg);
                                        }

                                        if (__errNo != 0) {
                                            _rtn.wStatus = "SUN_SetIVR Failed";
                                            _rtn.wStatusMsg = "All Password OK But SUN_SetIVR Failed";
                                            _rtn.wMsgNo = __errNo ?? 999;
                                            _rtn.wSuccess = false;
                                            _rtn.wMsg += __errMsg;
                                            _isValid = false;

                                            // Wait for Send Result Status to TG service by its' API

                                            return _rtn;
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "IVR Reseted";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                            // Wait for Send Result Status to TG service by its' API
                                        }
                                        #endregion
                                        break;
                                    case "SETCREDIT":
                                        #region SETCREDIT

                                        _rtn.wStatus = "OK";
                                        _rtn.wStatusMsg = "SETCREDIT success";
                                        _rtn.wMsgNo = 0;
                                        _rtn.wSuccess = true;
                                        _rtn.wMsg = "Success";

                                        _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        #endregion
                                        break;
                                    case "IVR_RESET":
                                        #region IVR_RESET

                                        _rtn.wStatus = "OK";
                                        _rtn.wStatusMsg = "IVR_RESET success";
                                        _rtn.wMsgNo = 0;
                                        _rtn.wSuccess = true;
                                        _rtn.wMsg = "Success";

                                        _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        #endregion
                                        break;
                                    case "IVR_CHANGE":
                                        #region IVR_CHANGE

                                        _rtn.wStatus = "OK";
                                        _rtn.wStatusMsg = "IVR_CHANGE success";
                                        _rtn.wMsgNo = 0;
                                        _rtn.wSuccess = true;
                                        _rtn.wMsg = "Success";

                                        _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        #endregion
                                        break;
                                    case "IVR_PARTIAL":
                                        #region IVR_PARTIAL

                                        _rtn.wStatus = "OK";
                                        _rtn.wStatusMsg = "IVR_PARTIAL success";
                                        _rtn.wMsgNo = 0;
                                        _rtn.wSuccess = true;
                                        _rtn.wMsg = "Success";

                                        _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        #endregion
                                        break;
                                    case "SET_AUTH_ACCESS":
                                        #region SET_AUTH_ACCESS
                                        if (_requestData.SetAuthAccess_Data.Any()) {
                                            SetAuthAccess_Data _saad = new SetAuthAccess_Data();
                                            _saad = _requestData.SetAuthAccess_Data.FirstOrDefault();

                                            List<GetAgentAuthAccessLstResult> _tempAgentAuthAccessLstResult = new List<GetAgentAuthAccessLstResult>();
                                            string _agentCodeIn = _saad.AgentCodeInAuth;
                                            long _updBy = 1000000000;
                                            DateTime _updDt = DateTime.UtcNow.AddHours(8);
                                            foreach (var item in _saad.Lst) {
                                                _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                                    wAgentCodeIn = _agentCodeIn,
                                                    wAuTypeCode = item.wType,
                                                    wValue = Convert.ToChar(item.wValue),
                                                    wUpdBy = _updBy,
                                                    wUpdDt = _updDt
                                                });
                                            }

                                            string _pXMLString = string.Empty;
                                            _pXMLString = Transform.ToXML<GetAgentAuthAccessLstResult>(_tempAgentAuthAccessLstResult).InnerXml;

                                            _webApiInfo.SetAgentAuthAccess(_pXMLString, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AUTH_ACCESS Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AUTH_ACCESS Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AUTH_ACCESS Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        }
                                        #endregion
                                        break;
                                    case "SET_AGENT_AUTH":
                                        #region SET_AGENT_AUTH
                                        if (_requestData.SetAgentAuth_Data.Any()) {
                                            SetAgentAuth_Data _saad = new SetAgentAuth_Data();
                                            _saad = _requestData.SetAgentAuth_Data.FirstOrDefault();
                                            int _thisLv = 0;
                                            int _Level_wo_ShareGrp = 0;
                                            string[] _byTel = _saad.pTel.Split(',');
                                            string[] _byTelCode = _saad.pTelCode.Split(',');

                                            //Generate UsrSMSGroupSet
                                            List<GetUsrSMSGroupSetModel> UsrSMSGroupSet = new List<GetUsrSMSGroupSetModel>();
                                            List<Option> _sMSGroupTypeLst = new List<Option>();
                                            List<GetLookUpResult> _mlookup = _webApiInfo.GetLookUp().ToList();
                                            foreach (GetLookUpResult item in _mlookup.Where(q => q.wType == "SMSTYPE_AGENT" && q.wLang == "CHN_T" && (q.wCanSelect == 'Y')).OrderBy(o => o.wSeqNo)) {
                                                _sMSGroupTypeLst.Add(new Option() { Key = item.wCode, Title = item.wTitle });
                                            }
                                            foreach (var item in _sMSGroupTypeLst) {
                                                UsrSMSGroupSet.Add(new GetUsrSMSGroupSetModel() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A', RecordState = "I", wUpdBy = 1000000000 });
                                                UsrSMSGroupSet.Add(new GetUsrSMSGroupSetModel() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A', RecordState = "I", wUpdBy = 1000000000 });
                                            }

                                            //Generate CountryCode List
                                            List<GetCountryCodeResult> _getCountryCode = _webApiInfo.GetCountryCode().ToList();

                                            //Generate GetUsrSMSTel_ByUserResult
                                            List<GetUsrSMSTel_ByUserModel> _usrSMSTelChangeList = new List<GetUsrSMSTel_ByUserModel>();
                                            GetUsrSMSTel_ByUserModel _usrSMSTelChangeListItem = new GetUsrSMSTel_ByUserModel();

                                            _usrSMSTelChangeListItem.RowID = 0;
                                            _usrSMSTelChangeListItem.wAgentCodeIn = ".";
                                            _usrSMSTelChangeListItem.wSMSGrp = "TEL_GRP_APP";
                                            _usrSMSTelChangeListItem.wType = "AUTH";
                                            _usrSMSTelChangeListItem.RecordState = "I";

                                            for (int i = 0; i < _byTel.Length; i++) {
                                                //if ((_byTelCode[i] == "852" && _byTel[i].Length != 8) || (_byTelCode[i] == "86" && (_byTel[i].Length != 7 && _byTel[i].Length != 8 && _byTel[i].Length != 11))) {
                                                //    ShowMessage(DialogType.Error, Lang.msg_IncorrectLengthofTelNo);
                                                //    return false;
                                                //}

                                                _usrSMSTelChangeListItem = new GetUsrSMSTel_ByUserModel() {
                                                    RowID = 0,
                                                    wAgentCodeIn = "",
                                                    wSMSGrp = "TEL_GRP_APP",
                                                    wType = "AUTH",
                                                    RecordState = "I",
                                                    wDialCode = _byTelCode[i],
                                                    wTel = _byTel[i],
                                                    wCountryCode = _getCountryCode.First(item => item.wDialCode == Int32.Parse(_byTelCode[i])).wCountryCode

                                                };
                                                _usrSMSTelChangeList.Add(_usrSMSTelChangeListItem);
                                            }


                                            //Generate AgentDtlResult
                                            GetAgent_ByKeyResult _agentDtlResult = new GetAgent_ByKeyResult();
                                            List<GetAgent_ByKeyResult> _agentDtlResultList = new List<GetAgent_ByKeyResult>();
                                            GetAgent_ByKeyResult UpLvAgent = _webApiInfo.GetAgent_ByKey(_requestData.agentcodein).FirstOrDefault();
                                            if (UpLvAgent.RowID > 0) {
                                                _thisLv = (Convert.ToInt32(UpLvAgent.wAgentLevel) + 1);
                                                _Level_wo_ShareGrp = Convert.ToInt16(_thisLv) - (UpLvAgent.wShareLevel ?? 1);
                                            }
                                            _agentDtlResult = new GetAgent_ByKeyResult() {
                                                RowID = 0,
                                                wStatus = 'A',
                                                wType = _saad.pAgentType,
                                                wCompNo = 95,
                                                wSex = ' ',
                                                wLang1 = "CN",
                                                wLang2 = "EN",
                                                wCageCodeIn = "9500000001",
                                                wGroupNo = UpLvAgent.wGroupNo,
                                                wAgentNo = "",
                                                wAgentCodeIn = "",
                                                wUpLvlAgentCodeIn = UpLvAgent.wAgentCodeIn,
                                                wAgentLevel = _thisLv,
                                                wRelateAgentCodeIn = "",
                                                wAccountType = "1",
                                                wStoreLock = 'N',
                                                wStoreNegative = 'N',
                                                wStoreNoInt = "N",
                                                wCreateDate = LoginInfo.wInputDate ?? DateTime.Now.Date,
                                                wIsShareGrp = _thisLv == 2 ? 'Y' : 'N',
                                                wShareLevel = UpLvAgent.wShareLevel,
                                                wShareGrp = UpLvAgent.wShareGrp,
                                                wLineGrp = UpLvAgent.wLineGrp,
                                                wCanBeElite = ' ',
                                                wIsInterestedInGoft = ' ',
                                                wIsBindingMobileSunApps = ' ',
                                                wIsNameCardProvided = ' ',
                                                wOverseasVIPExp = ' ',
                                                wOverseasVIPExpDtl = "",
                                                wSpokenLang = "",
                                                wSpokenOther = "",
                                                wWrittenLang = "",
                                                wContactMethod = "",
                                                wLevelType = "",
                                                wHoldStoreCashChip = 0,
                                                wStoreNegativeAmt = 0,
                                                wIOUContractNo = "",
                                                wCashIOUContractNo = "",
                                                wIsDirectCreditAcc = 'N',
                                                wNoIVR = "N",
                                                wTelebetCurrCode = "CNY",
                                                wTelbCashType = "CREDIT",
                                                wCName = _saad.pName,
                                                wNickName = _saad.pNickName,
                                                wAuthIdentity = "APPSAUTH",
                                                wAgentType = _saad.pAgentType,
                                                wIDType = "",
                                                wIDNo = "",
                                                wUpdBy = 1000000000,
                                                wSync_IMMEDIATE = "Y",
                                                wPassptExpiry = null//_saad.pIdExpireDate
                                            };
                                            _agentDtlResult.wType = "AUTH";
                                            _agentDtlResult.wGroupNo = UpLvAgent.wGroupNo;
                                            _agentDtlResult.wAgentNo = UpLvAgent.wAgentNo;
                                            _agentDtlResult.wAgentCode = UpLvAgent.wAgentCode;
                                            _agentDtlResult.wAgentCode_Src = UpLvAgent.wAgentCode_Src;
                                            _agentDtlResult.wAgentCode_Old = UpLvAgent.wAgentCode_Old;
                                            _agentDtlResult.wAgentCode_Display = UpLvAgent.wAgentCode_Display;
                                            _agentDtlResult.wUpLvlAgentCodeIn = UpLvAgent.wAgentCodeIn;
                                            _agentDtlResult.wAgentLevel = UpLvAgent.wAgentLevel;
                                            _agentDtlResult.wStoreLock = 'N';
                                            _agentDtlResult.wStoreNegative = 'N';
                                            if (UpLvAgent.wAgentLevel.Equals("1")) {
                                                _agentDtlResult.wIsShareGrp = 'Y';
                                            }

                                            _agentDtlResult.wEliteMember = "";

                                            _agentDtlResultList.Add(_agentDtlResult);

                                            string _pXMLString = string.Empty;
                                            string _pXMLStr_UsrSMSTel = string.Empty;
                                            string _pXMLStr_UsrSMSGroupSet = string.Empty;
                                            string _pXMLStrAuthAccess = string.Empty;

                                            _pXMLString = Transform.ToXML<GetAgent_ByKeyResult>(_agentDtlResultList).InnerXml;
                                            _pXMLStr_UsrSMSTel = Transform.ToXML<GetUsrSMSTel_ByUserModel>(_usrSMSTelChangeList).InnerXml;
                                            _pXMLStr_UsrSMSGroupSet = Transform.ToXML<GetUsrSMSGroupSetModel>(UsrSMSGroupSet).InnerXml;

                                            _newAgentCodeIn = _webApiInfo.SetAgentInsert(_pXMLString, _pXMLStr_UsrSMSTel, _pXMLStr_UsrSMSGroupSet, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);


                                            if (!string.IsNullOrWhiteSpace(_newAgentCodeIn)) {
                                                List<GetAgentAuthAccessLstResult> _tempAgentAuthAccessLstResult = new List<GetAgentAuthAccessLstResult>();
                                                string _agentCodeIn = _newAgentCodeIn;
                                                long _updBy = 1000000000;
                                                DateTime _updDt = DateTime.UtcNow.AddHours(8);
                                                foreach (var item in _saad.Lst) {
                                                    _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                                        wAgentCodeIn = _agentCodeIn,
                                                        wAuTypeCode = item.wType,
                                                        wValue = Convert.ToChar(item.wValue),
                                                        wUpdBy = _updBy,
                                                        wUpdDt = _updDt
                                                    });
                                                }

                                                _pXMLStrAuthAccess = Transform.ToXML<GetAgentAuthAccessLstResult>(_tempAgentAuthAccessLstResult).InnerXml;

                                                _webApiInfo.SetAgentAuthAccess(_pXMLStrAuthAccess, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                            }

                                            //InsertIdPhoto2DB
                                            if (!string.IsNullOrWhiteSpace(_saad.pIdCardPhoto) && !string.IsNullOrWhiteSpace(_newAgentCodeIn)) {
                                                List<GetDocumentResult> photoLst = new List<GetDocumentResult>();
                                                photoLst.Add(new GetDocumentResult() {
                                                    RowID = 0,
                                                    wCageCodeIn = "9500000001",
                                                    wCompNo = 95,
                                                    wRefTable = "mAgent",
                                                    wRefRID = Convert.ToInt64(_newAgentCodeIn),
                                                    wStatus = 'A',
                                                    wType = "ID",
                                                    wUpdDt = DateTime.UtcNow.AddHours(8),
                                                    wCategory = "AGENT",
                                                    wDesc = "",
                                                    wDocExt = "jpg",
                                                    wDocName = "IDPhoto",
                                                    wUpdBy = 1000000000,
                                                    wSysRemark = "",
                                                    wSizeType = 'O'

                                                });
                                                SetDocumentRt rt = new SetDocumentRt() {
                                                    bActionType = 'I',
                                                    pDocumentModel = photoLst,
                                                    pByteFile = Convert.FromBase64String(_saad.pIdCardPhoto),
                                                    bMainCompNo = 95
                                                };
                                                string[] _fileExt = { "JPG", "JPEG", "PNG" };
                                                if (rt.pDocumentModel.Any()) {
                                                    if (_fileExt.Contains(rt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()))
                                                        rt.pByteFile = Share.Utils.ResampleJPG(rt.pByteFile);
                                                }

                                                var _docGuid = string.IsNullOrEmpty(rt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault()) ?
                                                    Share.Global.Func.GenGuid("DOC") :
                                                    rt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault();

                                                rt.pDocumentModel.Foreach(m => m.wGuid = _docGuid);

                                                rt.pDocumentModel.FirstOrDefault().wSizeType = 'O';
                                                string _pXMLStrPhoto = Transform.ToXML<GetDocumentResult>(rt.pDocumentModel).InnerXml;
                                                if (_fileExt.Contains(rt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && rt.bActionType == 'I' && rt.pDocumentModel.All(m => m.wSizeType == 'O' || m.wSizeType == null)) {
                                                    _webApiInfo.SetDocumentWithThumbnail(_pXMLStrPhoto, rt.pByteFile, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                                } else {
                                                    _webApiInfo.SetDocument(_pXMLStrPhoto, rt.pByteFile, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                }
                                            }

                                            //Sync Agent "SUNAppAgent"
                                            if (!string.IsNullOrWhiteSpace(_newAgentCodeIn)) {
                                                List<GetApiLogQueue_ReferRIDResult> _apilogData = _webApiInfo.GetApiLogQueue_ReferRID("SUNAppAgent_IMMEDIATE", long.Parse(_newAgentCodeIn));
                                                if (_apilogData.Count() > 0) {
                                                    foreach (var item in _apilogData) {
                                                        AcsUtils.ProcessSUNApp(item);
                                                    }
                                                }
                                            }

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AGENT_AUTH Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AGENT_AUTH Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AGENT_AUTH Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_OVERDUE_MARKER_SET": // SC1.1.7 SetAgentProfileOverdueMarkerSet 下線過期出碼通知
                                        #region SET_AG_OVERDUE_MARKER_SET
                                        if (_requestData.AgentProfile_OverdueMarkerSet_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_OverdueMarkerSet_Data);
                                            _webApiInfo.SetAgentProfileOverdueMarkerSet(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_OVERDUE_MARKER_SET Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_OVERDUE_MARKER_SET Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_OVERDUE_MARKER_SET Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;

                                    case "SET_AG_CONDITION_SET":  // SC1.1.8  SetAgentProfileConditionSet 下線戶口條件設定
                                        #region SET_AG_CONDITION_SET
                                        if (_requestData.AgentProfile_ConditionSet_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_ConditionSet_Data);

                                            _webApiInfo.SetAgentProfileConditionSet(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_CONDITION_SET Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_CONDITION_SET Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_CONDITION_SET Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_COMMSET":  // SC1.1.9  SetAgentProfileCommSet 佣金設定
                                        #region SET_AG_COMMSET
                                        if (_requestData.AgentProfile_CommSet_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_CommSet_Data);
                                            _webApiInfo.SetAgentProfileCommSet(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_COMMSET Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_COMMSET Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_COMMSET Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_COMMSET_LOCATION": // SC1.1.10  SetAgentProfileCommSetLocation 佣金設定-地区 Set
                                        #region SET_AG_COMMSET_LOCATION
                                        if (_requestData.AgentProfile_CommSetLocation_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_CommSetLocation_Data);
                                            _webApiInfo.SetAgentProfileCommSetLocation(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_COMMSET_LOCATION Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_COMMSET_LOCATION Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_COMMSET_LOCATION Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_COMMSET_COMP":   // SC1.1.11   SetAgentProfileCommSetComp 佣金設定-公司 Set
                                        #region SET_AG_COMMSET_COMP
                                        if (_requestData.AgentProfile_CommSetComp_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_CommSetComp_Data);

                                            _webApiInfo.SetAgentProfileCommSetComp(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_COMMSET_COMP Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_COMMSET_COMP Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_COMMSET_COMP Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_COMMSET_CURRCODE": //SC1.1.12  SetAgentProfileCommSetCurrCode  佣金設定-貨幣 Set
                                        #region SET_AG_COMMSET_CURRCODE
                                        if (_requestData.AgentProfile_CommSetCurrCode_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_CommSetCurrCode_Data);
                                            _webApiInfo.SetAgentProfileCommSetCurrCode(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_COMMSET_CURRCODE Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_COMMSET_CURRCODE Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_COMMSET_CURRCODE Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_BPLAYRATIO":  // SC1.1.13  SetAgentProfileBPlayRatio B仔佔成
                                        #region SET_AG_BPLAYRATIO
                                        if (_requestData.AgentProfile_BPlayRatio_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_BPlayRatio_Data);

                                            _webApiInfo.SetAgentProfileBPlayRatio(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_BPLAYRATIO Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_BPLAYRATIO Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_BPLAYRATIO Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_BPLAYRATIO_COMP":  // SC1.1.14 SetAgentProfileBPlayRatioComp B仔佔成-地區
                                        #region SET_AG_BPLAYRATIO_COMP
                                        if (_requestData.AgentProfile_BPlayRatioComp_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_BPlayRatioComp_Data);
                                            _webApiInfo.SetAgentProfileBPlayRatioComp(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_BPLAYRATIO_COMP Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_BPLAYRATIO_COMP Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_BPLAYRATIO_COMP Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_SELF_CONDITIONSET": // SC1.1.15 SetAgentProfileSelfConditionSet 下線獨立戶口設置 （本戶口設定）
                                        #region SET_AG_SELF_CONDITIONSET
                                        if (_requestData.AgentProfile_SelfConditionSet_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_SelfConditionSet_Data);
                                            _webApiInfo.SetAgentProfileSelfConditionSet(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_SELF_CONDITIONSET Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_SELF_CONDITIONSET Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_SELF_CONDITIONSET Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_DOWN_CONDITIONSET": // SC1.1.16 SetAgentProfileDownConditionSet 下線獨立戶口設置 （下線戶口設定)
                                        #region SET_AG_DOWN_CONDITIONSET
                                        if (_requestData.AgentProfile_DownConditionSet_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_DownConditionSet_Data);
                                            _webApiInfo.SetAgentProfileDownConditionSet(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_DOWN_CONDITIONSET Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_DOWN_CONDITIONSET Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_DOWN_CONDITIONSET Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_HOLD_CHIP_TRAN": // SC1.1.17 SetAgentProfileHoldChipTran 凍結下線存款
                                        #region SET_AG_HOLD_CHIP_TRAN
                                        if (_requestData.AgentProfile_HoldChipTran_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_HoldChipTran_Data);
                                            _webApiInfo.SetAgentProfileHoldChipTran(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_HOLD_CHIP_TRAN Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_HOLD_CHIP_TRAN Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_HOLD_CHIP_TRAN Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_CANCEL_HOLD_CHIP_TRAN": // SC1.1.18 SetAgentProfileCancelHoldChipTran 凍結下線存款  (取消)
                                        #region SET_AG_CANCEL_HOLD_CHIP_TRAN
                                        if (_requestData.AgentProfile_CancelHoldChipTran_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_CancelHoldChipTran_Data);
                                            _webApiInfo.SetAgentProfileCancelHoldChipTran(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_CANCEL_HOLD_CHIP_TRAN Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_CANCEL_HOLD_CHIP_TRAN Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_CANCEL_HOLD_CHIP_TRAN Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_ENABLE_APPS_SETTING":// SC1.1.19 SetAgentProfileSetEnableAppsSetting 股東是否可在APP進行修改
                                        #region SET_AG_ENABLE_APPS_SETTING
                                        if (_requestData.AgentProfile_EnableAppsSetting_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_EnableAppsSetting_Data);
                                            _webApiInfo.SetAgentProfileSetEnableAppsSetting(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_ENABLE_APPS_SETTING Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_ENABLE_APPS_SETTING Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_ENABLE_APPS_SETTING Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "SET_AG_CREDIT_SET":// SC1.1.20 SetAgentProfileCreditSet 下線獨立戶口設置 （批額設定）
                                        #region SET_AG_CREDIT_SET
                                        if (_requestData.AgentProfile_CreditSet_Data.Any()) {
                                            string _pBaseJson = string.Empty;
                                            string _pJson = string.Empty;
                                            _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                            _pJson = JsonConvert.SerializeObject(_requestData.AgentProfile_CreditSet_Data);
                                            _webApiInfo.SetAgentProfileCreditSet(_pBaseJson, _pJson, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            if (_apiDone_ErrCode != 0) {
                                                _rtn.wStatus = "SET_AG_CREDIT_SET Failed";
                                                _rtn.wStatusMsg = "All Password OK But SET_AG_CREDIT_SET Failed";
                                                _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _apiDone_ErrMsg;
                                                _isValid = false;

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                return _rtn;
                                            } else {
                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "SET_AG_CREDIT_SET Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                            }
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "Password OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                    case "RESERVATION_IVR":
                                        #region RESERVATION_IVR

                                        _webApiInfo.SetPitTranRequestApi_IVR(new SetPitTranRequestApi_IVRRt() {
                                            pUUID = _requestData.guid,
                                            pRequestID = _rp.wRequestID,
                                            pAgentCodeIn_Auth = (string.IsNullOrEmpty(_requestData.agentcodein_auth) ? _requestData.agentcodein : _requestData.agentcodein_auth),
                                            pIVRPWD = _IVRPassword
                                        }
                                        , ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                        if (_apiDone_ErrCode != 0) {
                                            _rtn.wStatus = "RESERVATION_IVR Failed";
                                            _rtn.wStatusMsg = "All Password OK But RESERVATION_IVR Failed";
                                            _rtn.wMsgNo = _apiDone_ErrCode ?? 999;
                                            _rtn.wSuccess = false;
                                            _rtn.wMsg += _apiDone_ErrMsg;
                                            _isValid = false;

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                            return _rtn;
                                        } else {
                                            _rtn.wStatus = "OK";
                                            _rtn.wStatusMsg = "RESERVATION_IVR OK";
                                            _rtn.wMsgNo = 0;
                                            _rtn.wSuccess = true;
                                            _rtn.wMsg = "Success";

                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
                                        #endregion
                                        break;
                                }
                                break;
                            case "IPAD3BO":
                                switch (_requestData.sys_function) {
                                    case "IVR_PARTIAL_CHANGE":
                                        #region IVR_PARTIAL_CHANGE

                                        _requestData.verify_digits = "";
                                        _requestData.sys_function = "IVR_CHANGE";
                                        _requestData.SUN_APPIVR_Data.FirstOrDefault().action = "C";

                                        string _NewRequest = JsonConvert.SerializeObject(_requestData);

                                        List<SC_SetRequestIDResult> _Request_resultLst = _webApiInfo.SC_SetRequestID(_NewRequest, _requestData.license_key, _requestData.sys_source, _requestData.sys_function, _requestData.agentcodein, _requestData.agentcodein_auth, _requestData.guid, ref __errNo, ref __errMsg);

                                        if (__errNo != 0) {
                                            _rtn.wMsgNo = __errNo ?? 999;
                                            _rtn.wSuccess = false;
                                            _rtn.wMsg += __errMsg;
                                            _isValid = false;
                                            return _rtn;
                                        } else {

                                            try {
                                                List<GetAgentByCodeInResult> _agent = _webApiInfo.GetAgentByCodeIn(String.IsNullOrEmpty(_requestData.agentcodein_auth) ? _requestData.agentcodein : _requestData.agentcodein_auth);

                                                Ipad3Bo_PostAgentPasswordActionModel _postrt = new Ipad3Bo_PostAgentPasswordActionModel();
                                                _postrt.ptoken = _Request_resultLst.FirstOrDefault().wRequestID.ToString();
                                                _postrt.pdevice = _requestData.SUN_APPIVR_Data.FirstOrDefault().Device;
                                                _postrt.pAction = _requestData.SUN_APPIVR_Data.FirstOrDefault().action;
                                                _postrt.wAgentCode = _agent.FirstOrDefault().wAgentCode;
                                                _postrt.wAgentCodeIn = _agent.FirstOrDefault().wAgentCodeIn;
                                                _postrt.wCName = _agent.FirstOrDefault().wCName;
                                                _postrt.wAccountType = _agent.FirstOrDefault().wAccountType;
                                                _postrt.wLanguage = _agent.FirstOrDefault().wLang1;

                                                //Ipad3BoUtils _postIpad3BO = new Ipad3BoUtils();
                                                //_postIpad3BO.Ipad3Bo_PostAgentPasswordAction(_postrt, ref __errNo, ref __errMsg);
                                                _rtn.wRtnStr = JsonConvert.SerializeObject(_postrt);

                                            } catch (Exception ex) {
                                                __errNo = 999;
                                                __errMsg = ex.Message;
                                            }


                                            if (__errNo != 0) {
                                                _rtn.wMsgNo = __errNo ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += __errMsg;
                                                _isValid = false;
                                                return _rtn;
                                            } else {

                                                _rtn.wStatus = "OK";
                                                _rtn.wStatusMsg = "Success";
                                                _rtn.wMsgNo = 0;
                                                _rtn.wSuccess = true;
                                                _rtn.wMsg = "Success";

                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                            }
                                        }
                                        #endregion
                                        break;
                                }
                                break;
                            case "SUNTRIP":
                                // 如果 sys_function = SET_AGENT_AUTH / SET_AUTH_ACCESS, 會用番 SUN logic
                                if (_requestData.sys_function == "SET_AGENT_AUTH" || _requestData.sys_function == "SET_AUTH_ACCESS") {
                                    goto CaseSUN;
                                }
                                
                                switch (_requestData.sys_function) {
                                    case "SYNC_EXPENSE":
                                    case "SYNC_EXPENSE_V2":
                                        #region SYNC_EXPENSE
                                        List<SyncExpenseRt> _rtLst = new List<SyncExpenseRt>();
                                        List<string> _rtnExpenseRid = new List<string>();
                                        SyncExpenseRtn _syncExpRtn = new SyncExpenseRtn();
                                        _rtn.wSuccess = false;
                                        var sShoppingStr = EXP_CATEGORY.SHOPPING.ToString();
                                        _rtLst = (from q in _requestData.SunTrip_SyncExpense_Data
                                                  select new SyncExpenseRt() {
                                                      acsRowId = q.acsRowId,
                                                      dataSource = q.dataSource,
                                                      compNo = q.compNo,
                                                      agentCodeIn = q.agentCodeIn,
                                                      customerName = q.customerName,
                                                      debitDate = q.debitDate,
                                                      expenseDatetime = q.expenseDatetime,
                                                      type = (EXP_TYPE_CODE)Enum.Parse(typeof(EXP_TYPE_CODE), q.type, true),
                                                      unit = q.unit,
                                                      unitPrice = q.unitPrice,
                                                      voucherNo = q.voucherNo,
                                                      referenceNo = q.referenceNo,
                                                      debitAmount = q.debitAmount,
                                                      expenseAmount = q.expenseAmount,
                                                      remark = q.remark,
                                                      expCategory = (EXP_CATEGORY)Enum.Parse(typeof(EXP_CATEGORY), q.expCategory, true),
                                                      operation = OPERATION.INSERT,
                                                      acsRefundRid = 0,
                                                      shopName = q.shopName,
                                                      productDetail = q.productDetail,
                                                      currCode = string.IsNullOrEmpty(q.currCode) ? (EXP_CURRCODE?)null : (EXP_CURRCODE)Enum.Parse(typeof(EXP_CURRCODE), q.currCode, true),
                                                      expType = q.expCategory.Equals(sShoppingStr) ? EXP_TYPE.E : EXP_TYPE.I,
                                                  }).ToList();

                                        foreach (SyncExpenseRt _rt in _rtLst) {
                                            _syncExpRtn = SyncExpense(_rt);
                                            _rtn.wMsgNo = _syncExpRtn.wMsgNo;
                                            _rtn.wMsg = _syncExpRtn.wMsg;
                                            _rtn.wSuccess = _rtn.wSuccess || (_syncExpRtn.wMsgNo == 0);
                                            if (_syncExpRtn.wSuccess) {
                                                _rtnExpenseRid.Add(_rtn.wRtnStr);
                                            }
                                            //else {
                                            //    return _rtn;
                                            //}
                                        }
                                        if (_rtnExpenseRid.Count > 0) {
                                            _rtn.wRtnStr = _rtnExpenseRid.Aggregate((i, j) => i + "," + j);
                                        }

                                        _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", (_syncExpRtn.wSuccess) ? 'Y' : 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        #endregion
                                        break;
                                }
                                break;
                            case "PITPAD":
                                _rtn.wStatus = "OK";
                                _rtn.wStatusMsg = "IVR SUCCESS";
                                _rtn.wMsgNo = 0;
                                _rtn.wSuccess = true;
                                _rtn.wMsg = "Success";

                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                break;

                            case "SUNPOS":
                                switch (_requestData.sys_function) {
                                    case "QR_EXPENSE":
                                        #region QR_EXPENSE
                                        int? _rtnErrCd = 0;
                                        string _rtnMsg = string.Empty;
                                        var requestSubData = _requestData.BTM_SubmitExpense_Data.FirstOrDefault();
                                        if (requestSubData != null) {
                                            BTMExpenseService expenseService = new BTMExpenseService();
                                            SC_NotifyExpenseRt request = new SC_NotifyExpenseRt();

                                            try {
                                                BTMSubmitExpenseRt _rt = new BTMSubmitExpenseRt() {
                                                    wAgentCodeIn = _requestData.agentcodein,
                                                    wRequestAgentCodeIn = requestSubData.agent_codein,
                                                    wType = (EXP_TYPE_CODE)Enum.Parse(typeof(EXP_TYPE_CODE), requestSubData.tx_type, true),
                                                    wCurrCode = requestSubData.currency,
                                                    wExpenseAmount = requestSubData.amount,
                                                    wRemark = requestSubData.exp_remarks,
                                                    wExpLocation = requestSubData.pos_position,
                                                    //wCardCodeIn = requestSubData.btm_card_no
                                                    wCardCodeIn = string.Empty
                                                };

                                                using (ApiSCDataContext _dc = new ApiSCDataContext(__cs)) {
                                                    _dc.SUNPOS_SetExpTran(_rt.wAgentCodeIn, _rt.wRequestAgentCodeIn, _rt.wType.ToString(), _rt.wCurrCode, _rt.wExpenseAmount, _rt.wRemark, _rt.wExpLocation, _rt.wCardCodeIn, ref _rtnErrCd, ref _rtnMsg);
                                                }
                                                if (_rtnErrCd == 0) {
                                                    _rtn.wStatus = "OK";
                                                    _rtn.wStatusMsg = "SUNPOS Expense Transfered";
                                                    _rtn.wMsgNo = 0;
                                                    _rtn.wSuccess = true;
                                                    _rtn.wMsg = "Success";

                                                    _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                } else {
                                                    _rtn.wStatus = "SUNPOS SetExpTransfer Failed";
                                                    _rtn.wStatusMsg = "All Password OK But SUNPOS_SetExpTransfer Failed";
                                                    _rtn.wMsgNo = _rtnErrCd ?? 999;
                                                    _rtn.wSuccess = false;
                                                    _rtn.wMsg += _rtnMsg;
                                                    _isValid = false;

                                                    _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                                }

                                                request.requestId = _rp.wRequestID;
                                                request.code = _rtn.wMsgNo;

                                                //expenseService.NotifyExpense(request, ref __errMsg);
                                            } catch (Exception _ex) {
                                                _rtn.wStatus = "SUNPOS SetExpTransfer Failed";
                                                _rtn.wStatusMsg = "All Password OK But SUNPOS_SetExpTransfer Failed";
                                                _rtn.wMsgNo = _rtnErrCd ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _ex.Message;
                                                _isValid = false;
                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                                request.requestId = _rp.wRequestID;
                                                request.code = _rtn.wMsgNo;
                                                //expenseService.NotifyExpense(request, ref __errMsg);
                                            }
                                        } else {
                                            _rtn.wStatus = "SUNPOS SetExpTransfer Failed";
                                            _rtn.wStatusMsg = "All Password OK But SUNPOS_SetExpTransfer Failed due to null BTM_SubmitExpense_Data";
                                            _rtn.wMsgNo = 999;
                                            _rtn.wSuccess = false;
                                            _rtn.wMsg += "BTM_SubmitExpense_Data cannot be null.";
                                            _isValid = false;
                                        }
                                        #endregion
                                        break;
                                }
                                break;
                            case "BTM":
                            case "ROLLSMARY":
                                switch (_requestData.sys_function) {
                                    case "QR_EXPENSE":
                                        #region QR_EXPENSE
                                        int? _rtnErrCd = 0;
                                        string _rtnMsg = string.Empty;
                                        var requestSubData = _requestData.BTM_SubmitExpense_Data.FirstOrDefault();
                                        if (requestSubData != null) {
                                            BTMExpenseService expenseService = new BTMExpenseService();
                                            SC_NotifyExpenseRt request = new SC_NotifyExpenseRt();

                                            try {
                                                BTMSubmitExpenseRt _rt = new BTMSubmitExpenseRt() {
                                                    wAgentCodeIn = _requestData.agentcodein,
                                                    wRequestAgentCodeIn = requestSubData.agent_codein,
                                                    wType = (EXP_TYPE_CODE)Enum.Parse(typeof(EXP_TYPE_CODE), requestSubData.tx_type, true),
                                                    wCurrCode = requestSubData.currency,
                                                    wExpenseAmount = requestSubData.amount,
                                                    wRemark = requestSubData.exp_remarks,
                                                    wExpLocation = requestSubData.pos_position,
                                                    //wCardCodeIn = requestSubData.btm_card_no
                                                    wCardCodeIn = string.Empty
                                                };

                                                using (ApiSCDataContext _dc = new ApiSCDataContext(__cs)) {
                                                    _dc.BTM_SetExpTran(_rt.wAgentCodeIn, _rt.wRequestAgentCodeIn, _rt.wType.ToString(), _rt.wCurrCode, _rt.wExpenseAmount, _rt.wRemark, _rt.wExpLocation, _rt.wCardCodeIn, ref _rtnErrCd, ref _rtnMsg);
                                                }
                                                if (_rtnErrCd == 0) {
                                                    _rtn.wStatus = "OK";
                                                    _rtn.wStatusMsg = "BTM Expense Transfered";
                                                    _rtn.wMsgNo = 0;
                                                    _rtn.wSuccess = true;
                                                    _rtn.wMsg = "Success";

                                                    _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                } else {
                                                    _rtn.wStatus = "BTM SetExpTransfer Failed";
                                                    _rtn.wStatusMsg = "All Password OK But SetExpTransfer Failed";
                                                    _rtn.wMsgNo = _rtnErrCd ?? 999;
                                                    _rtn.wSuccess = false;
                                                    _rtn.wMsg += _rtnMsg;
                                                    _isValid = false;

                                                    _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                                }

                                                request.requestId = _rp.wRequestID;
                                                request.code = _rtn.wMsgNo;

                                                expenseService.NotifyExpense(request, ref __errMsg);
                                            } catch (Exception _ex) {
                                                _rtn.wStatus = "BTM SetExpTransfer Failed";
                                                _rtn.wStatusMsg = "All Password OK But SetExpTransfer Failed";
                                                _rtn.wMsgNo = _rtnErrCd ?? 999;
                                                _rtn.wSuccess = false;
                                                _rtn.wMsg += _ex.Message;
                                                _isValid = false;
                                                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                                request.requestId = _rp.wRequestID;
                                                request.code = _rtn.wMsgNo;
                                                expenseService.NotifyExpense(request, ref __errMsg);
                                            }
                                        } else {
                                            _rtn.wStatus = "BTM SetExpTransfer Failed";
                                            _rtn.wStatusMsg = "All Password OK But SetExpTransfer Failed due to null BTM_SubmitExpense_Data";
                                            _rtn.wMsgNo = 999;
                                            _rtn.wSuccess = false;
                                            _rtn.wMsg += "BTM_SubmitExpense_Data cannot be null.";
                                            _isValid = false;
                                        }
                                        #endregion
                                        break;
                                }
                                break;
                        }

                        if (new string[] { "SUN", "IPAD3BO" }.Contains(_systemCode)
                            && new string[] { "IVR_PARTIAL", "IVR_CHANGE", "IVR_RESET" }.Contains(_actionName)
                            && _request.wOtherRequest != null) {

                            //Close another Request
                            SC_GetRequestResult _Otherrequest = _webApiInfo.SC_GetRequest(_request.wOtherRequest ?? 0);

                            SetRequest _OtherrequestQueryData = JsonConvert.DeserializeObject<SetRequest>(_Otherrequest.wQueryStr);

                            try {
                                switch (_OtherrequestQueryData.sys_source) {
                                    case "IPAD3BO":

                                        List<GetAgentByCodeInResult> _agent = _webApiInfo.GetAgentByCodeIn(String.IsNullOrEmpty(_requestData.agentcodein_auth) ? _requestData.agentcodein : _requestData.agentcodein_auth);

                                        Ipad3Bo_PostAgentPasswordActionModel _IPAD3BOpostrt = new Ipad3Bo_PostAgentPasswordActionModel();
                                        _IPAD3BOpostrt.ptoken = _request.wOtherRequest.ToString();
                                        _IPAD3BOpostrt.pdevice = _OtherrequestQueryData.SUN_APPIVR_Data.FirstOrDefault().Device;
                                        _IPAD3BOpostrt.pAction = "Q";
                                        _IPAD3BOpostrt.wAgentCode = _agent.FirstOrDefault().wAgentCode;
                                        _IPAD3BOpostrt.wAgentCodeIn = _agent.FirstOrDefault().wAgentCodeIn;
                                        _IPAD3BOpostrt.wCName = _agent.FirstOrDefault().wCName;
                                        _IPAD3BOpostrt.wAccountType = _agent.FirstOrDefault().wAccountType;
                                        _IPAD3BOpostrt.wLanguage = _agent.FirstOrDefault().wLang1;

                                        Data.Helpers.Ipad3BoUtils _postIpad3BO = new Data.Helpers.Ipad3BoUtils();
                                        _postIpad3BO.SC_Ipad3Bo_PostAgentPasswordAction_Internal(_IPAD3BOpostrt, ref __errNo, ref __errMsg);

                                        break;
                                    case "SUN":

                                        string _sunlicenseKey = _webApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "APPIVR_TOKEN" }, ref __errMsg).Select(s => s.wValue).FirstOrDefault();

                                        SetIVRAction _Sunpostrt = new SetIVRAction();

                                        _Sunpostrt.token = _sunlicenseKey;
                                        _Sunpostrt.request_id = _request.wOtherRequest ?? 0;
                                        _Sunpostrt.GUID = _OtherrequestQueryData.guid;
                                        _Sunpostrt.agent_codein = String.IsNullOrEmpty(_requestData.agentcodein_auth) ? _requestData.agentcodein : _requestData.agentcodein_auth;
                                        _Sunpostrt.SMS_number = _request.wOtherRequest.ToString().Substring(6, 8);
                                        _Sunpostrt.action = "T";
                                        _Sunpostrt.verify_digits = _OtherrequestQueryData.verify_digits;
                                        _Sunpostrt.Tel_code = _OtherrequestQueryData.dial_code;
                                        _Sunpostrt.Tel = _OtherrequestQueryData.tel;

                                        _IVRInfo.SetIVRAction(_Sunpostrt);

                                        break;
                                    default:
                                        break;
                                }
                            } catch (Exception) {

                            }


                        }


                    }

                    if (new string[] { "SUN", "IPAD3BO" }.Contains(_systemCode)
                        && new string[] { "IVR_PARTIAL", "IVR_CHANGE", "IVR_RESET" }.Contains(_actionName)) {
                        _webApiInfo.SC_SetAppIVRStatus(_actionName, _rtn.wMsgNo.ToString(), _rtn.wMsg.ToString(), _guid, (!string.IsNullOrEmpty(_partialDigitStr) && _actionName != "IVR_CHANGE") ? _IVRPassword_PARTIAL : _IVRPassword, _appIVRNew, _partialDigitStr, pData, _rp.wRequestID, _rp.license_key, ref _appIVRRtnCode, ref _appIVRRtnMessage);

                        _rtn.wStatus = _appIVRRtnCode == 0 ? "OK" : "Push Fail";
                        _rtn.wStatusMsg = _appIVRRtnMessage;
                        _rtn.wMsgNo = _appIVRRtnCode;
                        _rtn.wSuccess = _appIVRRtnCode == 0;
                        _rtn.wMsg = _appIVRRtnCode == 0 ? "Success" : _appIVRRtnMessage;


                    }
                } else {
                    SC_GetTelRequestResult _tr = _webApiInfo.SC_GetTelRequest(_guid, ref _SC_GetTelErrCode, ref _SC_GetTelErrMsg);

                    if (_SC_GetTelErrCode == 0 && _tr != null) {
                        UpdateStatusModel _model = new UpdateStatusModel() {
                            guid = _guid,
                            type = "CISCO",
                            tel_ext = _tr.wTelExt_In,
                            datetime = DateTime.Now,
                            status = "1000"  // Close Guid 

                        };

                        _webApiInfo.SetPushData_APICall(_model, _tr, _rtn.wMsg);
                        _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                    }
                }


                if (_rp.wNotifyUrl != "" && _rp.wNotifyUrl != null) {
                    try {
                        string _url = _rp.wNotifyUrl;

                        Dictionary<string, string> _dict = new Dictionary<string, string>();
                        if (_url.Contains("AuthAccess")) {
                            _dict.Add("wAgentCodeIn", _newAgentCodeIn);
                        }

                        _dict.Add("wMachineName", _rtn.wMachineName);
                        _dict.Add("wMsg", _rtn.wMsg);
                        _dict.Add("wMsgNo", _rtn.wMsgNo.ToString());
                        _dict.Add("wRequestID", _rp.wRequestID.ToString());
                        _dict.Add("wStatus", _rtn.wStatus);
                        _dict.Add("wStatusMsg", _rtn.wStatusMsg);
                        _dict.Add("wSuccess", _rtn.wSuccess.ToString().ToLower());
                        string _res = Utils.PostDataToRESTSimple(_url, Utils.CreateFormattedPostRequest2(_dict), "JSON2");
                        string _postData = Utils.CreateFormattedPostRequest(_dict);

                        _webApiInfo.SetPostrUrlLog("NotifyUrl", _url, _postData, _res, _rp.wRequestID);
                    } catch (Exception ex) {

                        string notify_errmsg = "";
                        int? notify_errCode = 0;
                        _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'L', ex.Message + "  " + pData, ref notify_errCode, ref notify_errmsg);

                    }
                }




            } catch (Exception ex) {

                string e_errmsg = "";
                int? e_errCode = 0;
                _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', ex.Message + "  " + pData, ref e_errCode, ref e_errmsg);


                _rtn.wMsgNo = 999;
                _rtn.wSuccess = false;
                _rtn.wMsg += ex.Message;

                _rtn.ThrowException(ex);


            }

            return _rtn;

        }

        //------------------------------------------------------------------------------------------------------------------------------------------------------------

        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public SC_SetVerifyAllPass SetVerifyAllPass_Ext(SetVerifyAllPassLst_Ext pData) {
            SC_SetVerifyAllPass _rtn = new SC_SetVerifyAllPass();

            //orther party direct call with sctoken + pin
            string _sctoken_str = "";
            try {
                _sctoken_str = API_Cryptography.Decrypt(__privatekey_SCService, pData.sctoken);
            } catch (Exception ex) {

                _rtn.wMsgNo = 999;
                _rtn.wSuccess = false;
                _rtn.wMsg += ex.Message;

                return _rtn;
            }
            
            var _sctoken_json = JsonConvert.DeserializeObject<dynamic>(_sctoken_str);

            SetVerifyAllPassLst _data = new SetVerifyAllPassLst() {
                license_key = "42e1b32782cf58bc453499d5177c6c7d"
                , sys_source = _sctoken_json["ss"]
                , sys_function = _sctoken_json["sf"]
                , wRequestID = _sctoken_json["requestId"]
                , wIVRPassword = pData.wIVRPassword
            };

            if (_sctoken_json["ss"] != "SUNPOS" && _sctoken_json["sf"] != "QR_EXPENSE") {
                _rtn.wMsgNo = 999;
                _rtn.wSuccess = false;
                _rtn.wMsg += "Type not support";

                return _rtn;
            }

            try {
                _rtn = SetVerifyAllPass("", _data);

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        //------------------------------------------------------------------------------------------------------------------------------------------------------------

        /// <summary>
        /// 1.3 Set Reset Request ID' OTP
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public SC_SetResetOTP SetResetOTP(string pData) {
            {
                SC_SetResetOTP _rtn = new SC_SetResetOTP();

                bool _isValid = true;
                try {
                    SetResetOTP _rp = JsonConvert.DeserializeObject<SetResetOTP>(pData);

                    string _test = "";

                    _test = GetHash("SCtest-success-m123456-dewDJmiafqb7VeSxOKtE1L3r2tMy6FA55UVMofxl6G5rBrL8mlahUf");

                    //checking parameters
                    if (_rp != null) {
                        if (String.IsNullOrEmpty(_rp.license_key)) {
                            _rtn.wMsgNo = 20000001;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Missing parameter: license_key; ";
                            _isValid = false;
                        } else if (string.IsNullOrEmpty(_rp.sys_source)) {
                            _rtn.wMsgNo = 20000002;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Missing parameter: sys_source ";
                            _isValid = false;
                        } else if (string.IsNullOrEmpty(_rp.wRequestID.ToString())) {
                            _rtn.wMsgNo = 20000007;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Missing parameter: wRequestID ";
                            _isValid = false;
                        }
                    }

                    if (_isValid) {

                        List<SC_SetResetOTPResult> _resultLst = _webApiInfo.SC_SetResetOTP(_rp.license_key, _rp.sys_source, _rp.wRequestID, ref __errNo, ref __errMsg);

                        if (__errNo != 0) {
                            _rtn.wMsgNo = __errNo ?? 999;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += __errMsg;
                            _isValid = false;
                            return _rtn;
                        } else {
                            if (_resultLst.Count > 0) {
                                SC_SetResetOTPResult _rec = _resultLst.FirstOrDefault();
                                Data.RequestModels.SMS.SetTransferSMSRt _smsRt = new Data.RequestModels.SMS.SetTransferSMSRt() {
                                    pTelNo = "+" + _rec.wDial_Code + "-" + _rec.wTel,
                                    pAgentCodeIn = _rec.wAgentCodeIn,
                                    pResult = _resultLst.FirstOrDefault().wOneTimePassword,
                                    pSMSType = SMSTemplateType.SMS_ONETIME_PW,
                                    pRowID = _resultLst.FirstOrDefault().wRequestID,
                                    pCompNo = 95
                                };
                                string _smsResultMsg = "";
                                //_smsInfo.SetTransferSMS(_smsRt, ref _smsResultMsg);
                                if (_rec.wDial_Code == "86")
                                    _smsResultMsg = _smsInfo.SetOneTimePassword(_rec.wDial_Code, _rec.wTel, _rec.wAgentCodeIn, _resultLst.FirstOrDefault().wOneTimePassword, _resultLst.FirstOrDefault().wRequestID);
                                else
                                    _smsInfo.SetTransferSMS(_smsRt, ref _smsResultMsg);

                                _rtn.wMsgNo = _smsResultMsg == "OK" ? 0 : 999;
                                _rtn.wSuccess = _smsResultMsg == "OK" ? true : false;
                                _rtn.wMsg = _smsResultMsg == "OK" ? "Success" : _smsResultMsg;
                            } else {
                                _rtn.wMsgNo = 20000012;
                                _rtn.wSuccess = false;
                                _rtn.wMsg = "Unexpected Error: No record return";
                            }
                        }

                    }
                } catch (Exception ex) {
                    _rtn.ThrowException(ex);
                }
                return _rtn;

            }
        }

        // 1.4 Get The Request ID  Remain Time (in Seconds)
        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public SC_GetRequestIDRemainTime GetRequestIDRemainTime(SC_GetRequestIDRemainTimeRt _rp) {
            SC_GetRequestIDRemainTime _rtn = new SC_GetRequestIDRemainTime();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.RequestId == null) {
                        _rtn.wMsgNo = 4;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: Request ID;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    SC_GetRequestIDRemainTimeResult _resultLst = _webApiInfo.SC_GetRequestIDRemainTime(_rp, ref __errNo, ref __errMsg);
                    if (_resultLst != null) {
                        _rtn.RemainTime = _resultLst.wRemainTime ?? 0;
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.RemainTime = 0;
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 2.1 Get Service Counter (CRM) 服務櫃台
        [HttpPost]
        public SC_GetServiceCounterRtn GetServiceCounter(SC_GetServiceCounterRt _rp) {
            SC_GetServiceCounterRtn _rtn = new SC_GetServiceCounterRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<SC_GetServiceCounterResult> _resultLst = _webApiInfo.SC_GetServiceCounter(_rp, ref __errNo, ref __errMsg);
                    if (_resultLst != null) {
                        foreach (SC_GetServiceCounterResult rc in _resultLst) {
                            _rtn.data.Add(new SC_GetServiceCounter_Data() {
                                wServiceCounterRid = rc.RowID,
                                wName = rc.wName,
                                wSeqNo = rc.wSeqNo
                            });
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 2.2 Get RollsMary Department
        [HttpPost]
        public SC_GetDepartmentRtn GetDepartment(SC_GetDepartmentRt _rp) {
            SC_GetDepartmentRtn _rtn = new SC_GetDepartmentRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<SC_GetDepartmentResult> _resultLst = _webApiInfo.SC_GetDepartment(_rp, ref __errNo, ref __errMsg);
                    if (_resultLst != null) {
                        foreach (SC_GetDepartmentResult rc in _resultLst) {
                            _rtn.data.Add(new SC_GetDepartment_Data() {
                                wCode = rc.wCode,
                                wName = rc.wName,
                                wSeqNo = rc.wSeqNo
                            });
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 2.3 Get RollsMary User List
        [HttpPost]
        public SC_GetUserListRtn GetUserList(SC_GetUserListRt _rp) {
            SC_GetUserListRtn _rtn = new SC_GetUserListRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<SC_GetUserListResult> _resultLst = _webApiInfo.SC_GetUserList(_rp, ref __errNo, ref __errMsg);
                    if (_resultLst != null) {
                        foreach (SC_GetUserListResult rc in _resultLst) {
                            _rtn.data.Add(new SC_GetUserList_Data() {
                                wUsrRid = rc.RowID,
                                wName = rc.wName,
                                wADAccount = rc.wADAccount,
                                wDeptCd = rc.wDept
                            });
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 2.4 Get Advice and Requirement Type
        [HttpPost]
        public SC_GetAdviceTypeRtn GetAdviceType(SC_GetAdviceTypeRt _rp) {
            SC_GetAdviceTypeRtn _rtn = new SC_GetAdviceTypeRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<SC_LookUpByTypeModel> _typeLst = new List<SC_LookUpByTypeModel>();

                    _typeLst.Add(new SC_LookUpByTypeModel() { wType = "ADVICE_TYPE" });
                    _typeLst.Add(new SC_LookUpByTypeModel() { wType = "ADVICE_SUB_TYPE" });

                    SC_GetLookUpByTypeListRt _rt = new SC_GetLookUpByTypeListRt() {
                        Type_Data = _typeLst,
                        wLangCd = _rp.wLangCd
                    };

                    List<SC_GetLookUpByTypeListResult> _resultLst = _webApiInfo.SC_GetLookUpByTypeList(_rt, ref __errNo, ref __errMsg);
                    if (_resultLst != null) {
                        foreach (SC_GetLookUpByTypeListResult rc in _resultLst.Where(q => q.wParentCode == "")) {
                            List<SC_AdviceSubTypeList_Data> _subType = new List<SC_AdviceSubTypeList_Data>();
                            foreach (SC_GetLookUpByTypeListResult _sub in _resultLst.Where(q => q.wParentCode == rc.wCode)) {
                                _subType.Add(new SC_AdviceSubTypeList_Data() { wSubTypeCode = _sub.wCode, wSubTypeName = _sub.wTitle });
                            }

                            _rtn.Type_data.Add(new SC_AdviceTypeList_Data() {
                                wTypeCode = rc.wCode,
                                wTypeName = rc.wTitle,
                                SubType_data = _subType
                            });
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 2.5 Get Task Sheet Type List (CRM)
        [HttpPost]
        public SC_GetTaskSheetTypeRtn GetTaskSheetType(SC_GetTaskSheetTypeRt _rp) {
            SC_GetTaskSheetTypeRtn _rtn = new SC_GetTaskSheetTypeRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {

                    List<SC_GetTaskSheetTypeListResult> _resultLst = _webApiInfo.SC_GetTaskSheetTypeList(_rp, ref __errNo, ref __errMsg);
                    if (_resultLst != null) {
                        foreach (SC_GetTaskSheetTypeListResult rc in _resultLst.Where(q => q.wParentCode == "")) {
                            List<SC_TaskSheetSubTypeList_Data> _subType = new List<SC_TaskSheetSubTypeList_Data>();
                            foreach (SC_GetTaskSheetTypeListResult _sub in _resultLst.Where(q => q.wParentCode == rc.wCode)) {
                                _subType.Add(new SC_TaskSheetSubTypeList_Data() { wSubTypeCode = _sub.wCode, wSubTypeName = _sub.wTitle });
                            }

                            _rtn.Type_data.Add(new SC_TaskSheetTypeList_Data() {
                                wTypeCode = rc.wCode,
                                wTypeName = rc.wTitle,
                                wDepartmentCode = rc.wDepartmentCode,
                                wDepartmentName = rc.wDepartmentName,
                                SubType_data = _subType
                            });
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 2.6 Get RollsMary Company List
        [HttpPost]
        public SC_GetCompanyListRtn GetCompanyList(SC_GetCompanyListRt _rp) {
            SC_GetCompanyListRtn _rtn = new SC_GetCompanyListRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<SC_GetCompanyListResult> _resultLst = _webApiInfo.SC_GetCompanyList(_rp, ref __errNo, ref __errMsg);
                    if (_resultLst != null) {
                        foreach (SC_GetCompanyListResult rc in _resultLst) {
                            _rtn.data.Add(new SC_GetCompanyList_Data() {
                                wCompNo = rc.wCompNo,
                                wName = rc.wName,
                                wSortSeq = rc.wSortSeq
                            });
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 2.7 Get Complaint Type and Channel (CRM)
        [HttpPost]
        public SC_GetComplaintTypeAndChannelRtn GetComplaintTypeAndChannel(SC_GetComplaintTypeAndChannelRt _rp) {
            SC_GetComplaintTypeAndChannelRtn _rtn = new SC_GetComplaintTypeAndChannelRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<SC_LookUpByTypeModel> _typeLst = new List<SC_LookUpByTypeModel>();

                    _typeLst.Add(new SC_LookUpByTypeModel() { wType = "COMPLAINT_FROM" });
                    _typeLst.Add(new SC_LookUpByTypeModel() { wType = "COMPLAINT_CATEGORY" });

                    SC_GetLookUpByTypeListRt _rt = new SC_GetLookUpByTypeListRt() {
                        Type_Data = _typeLst,
                        wLangCd = _rp.wLangCd
                    };

                    List<SC_GetLookUpByTypeListResult> _resultLst = _webApiInfo.SC_GetLookUpByTypeList(_rt, ref __errNo, ref __errMsg);
                    if (_resultLst != null) {
                        foreach (SC_GetLookUpByTypeListResult rc in _resultLst.OrderBy(s => s.wType).ThenBy(y => y.wCode)) {
                            _rtn.data.Add(new SC_GetComplaintTypeAndChannel_Data() {
                                wType = rc.wType,
                                wCode = rc.wCode,
                                wName = rc.wTitle
                            });
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }


        // 2.8 Get Group Advice And Requirement (CRM) 取集團意見及需求
        [HttpPost]
        public GetGrpAdviceAndReqRtn GetGrpAdviceAndReq(SC_GetAdviceAndReqRt _rp) {
            GetGrpAdviceAndReqRtn _rtn = new GetGrpAdviceAndReqRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    var Task1 = new Task<List<SC_GetAdviceAndReqResult>>(() => _webApiInfo.SC_GetAdviceAndReq(_rp, ref __errNo, ref __errMsg));
                    var Task2 = new Task<List<SC_GetTaskSheetByRelatedRidResult>>(() => _webApiInfo.SC_GetTaskSheetByRelatedRid((new SC_GetTaskSheetByRelatedRidRt() { pRelatedRid = _rp.RowID, pRelatedType = "eAdvice" }), ref __errNo, ref __errMsg));
                    Task1.Start();
                    Task2.Start();
                    Task.WaitAll(Task1, Task2);
                    List<SC_GetAdviceAndReqResult> _hdrLst = Task1.Result;
                    List<SC_GetTaskSheetByRelatedRidResult> _dtlLst = Task2.Result;

                    if (_hdrLst != null && _hdrLst.Count > 0) {
                        SC_GetAdviceAndReqResult hdr = _hdrLst.FirstOrDefault();
                        _rtn.Advice_Req_Data.Add(new AdviceReqList_Data() {
                            RowID = hdr.RowID,
                            wAim = hdr.wAim,
                            wDate = hdr.wDate,
                            wIsHighPriority = hdr.wIsHighPriority,
                            wAgentCodeIn = hdr.wAgentCodeIn,
                            wReceivedDeptCd = hdr.wReceivedDeptCd,
                            wReceivedBy = hdr.wReceivedBy,
                            wType = hdr.wType,
                            wSubType = hdr.wSubType,
                            wContent = hdr.wContent,
                            wAdviceStatus = hdr.wAdviceStatus
                        });


                        if (_dtlLst != null && _dtlLst.Count > 0) {
                            foreach (SC_GetTaskSheetByRelatedRidResult _rc in _dtlLst) {
                                _rtn.TaskSheet_Data.Add(new TaskSheetList_Data() {
                                    RowID = _rc.RowID,
                                    wCounterRid = _rc.wCounterRid,
                                    wDeptCd = _rc.wDeptCd,
                                    wDate = _rc.wDate,
                                    wTaskType = _rc.wTaskType,
                                    wSubTaskType = _rc.wSubTaskType,
                                    wRelateAgentCodeIn = _rc.wRelateAgentCodeIn,
                                    wIsInhouse = _rc.wIsInhouse,
                                    wContent = _rc.wContent,
                                    wRemark = _rc.wRemark,
                                    wFollowUpBy = _rc.wFollowUpBy,
                                    wUpdBy = _rc.wUpdBy,
                                    wTaskSheetStatus = _rc.wTaskSheetStatus
                                });
                            }
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 2.9 Get Complaint And Follow (CRM) 取投訴及跟進
        [HttpPost]
        public GetComplaintAndFollowRtn GetComplaintAndFollow(SC_GetComplaintRt _rp) {
            GetComplaintAndFollowRtn _rtn = new GetComplaintAndFollowRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    var Task1 = new Task<List<SC_GetComplaintResult>>(() => _webApiInfo.SC_GetComplaint(_rp, ref __errNo, ref __errMsg));
                    var Task2 = new Task<List<SC_GetComplaintFollowByComplaintRidResult>>(() => _webApiInfo.SC_GetComplaintFollowByComplaintRid((new SC_GetComplaintFollowByComplaintRidRt() { pComplaintRid = _rp.RowID }), ref __errNo, ref __errMsg));
                    Task1.Start();
                    Task2.Start();
                    Task.WaitAll(Task1, Task2);
                    List<SC_GetComplaintResult> _hdrLst = Task1.Result;
                    List<SC_GetComplaintFollowByComplaintRidResult> _dtlLst = Task2.Result;

                    if (_hdrLst != null) {
                        SC_GetComplaintResult hdr = _hdrLst.FirstOrDefault();
                        _rtn.Complaint_Data.Add(new ComplaintList_Data() {
                            RowID = hdr.RowID,
                            wTranDt = hdr.wTranDt,
                            wAgentCodeIn = hdr.wAgentCodeIn,
                            wComplainantName = hdr.wComplainantName,
                            wComplainantNickname = hdr.wComplainantNickname,
                            wComplainantTitle = hdr.wComplainantTitle,
                            wComplainantTel = hdr.wComplainantTel,
                            wType = hdr.wType,
                            wChannel = hdr.wChannel,
                            wReceivedBy = hdr.wReceivedBy,
                            wRefNo = hdr.wRefNo,
                            wReceivedDeptCd = hdr.wReceivedDeptCd,
                            wReceivedLocation = hdr.wReceivedLocation,
                            wComplaintBy = hdr.wComplainBy,
                            wComplainDeptCd = hdr.wComplainDeptCd,
                            wComplainLocation = hdr.wComplainLocation,
                            wComplainCompNo = hdr.wComplainCompNo,
                            wContent = hdr.wContent,
                            wComplaintStatus = hdr.wComplaintStatus,
                            wCancelRemark = hdr.wCancelRemark,
                            wUpdBy = hdr.wUpdBy,
                            wIntroduction = hdr.wIntroduction
                        });


                        if (_dtlLst != null && _dtlLst.Count > 0) {
                            foreach (SC_GetComplaintFollowByComplaintRidResult _rc in _dtlLst) {
                                _rtn.Follow_Data.Add(new FollowList_Data() {
                                    RowID = _rc.RowID,
                                    wTranDt = _rc.wTranDt,
                                    wFollowBy = _rc.wFollowBy,
                                    wFollowDeptCd = _rc.wFollowDeptCd,
                                    wContent = _rc.wContent,
                                    wSolveContent = _rc.wSolveContent,
                                    wPreventContent = _rc.wPreventContent,
                                    wStatus = _rc.wStatus,
                                    wUpdBy = _rc.wUpdBy
                                });
                            }
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }


        /// <summary>
        /// 3.1 Set Group Advice And Requirement (CRM) 集團意見及需求
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [HttpPost]
        public SC_SetGrpAdviceAndReqRtn SetGrpAdviceAndReq(SC_SetGrpAdviceAndReqRt _rt) {
            {
                SC_SetGrpAdviceAndReqRtn _rtn = new SC_SetGrpAdviceAndReqRtn();
                string[] _status = new string[] { "CANCEL", "CLOSE", "INPROGRESS", "OPEN", "REJECT" };
                string[] _isYesNo = new string[] { "Y", "N" };
                string[] _tasksheetStatus = new string[] { "C", "CL", "P" };
                bool _isValid = true;
                try {
                    //checking parameters
                    if (_rt != null) {
                        if (_rt.Advice_Req_Data != null && _rt.Advice_Req_Data.Count > 1) {
                            _rtn.wMsgNo = 302;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "CRM - Not allow more than one row for Advice_Req_Data";
                            _isValid = false;
                        } else if (_rt.Advice_Req_Data != null && !_isYesNo.Contains(_rt.Advice_Req_Data.FirstOrDefault().wIsHighPriority)) {
                            _rtn.wMsgNo = 314;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Invalid Y/N" + " - wIsHighPriority";
                            _isValid = false;
                        } else if (_rt.Advice_Req_Data != null && !_status.Contains(_rt.Advice_Req_Data.FirstOrDefault().wAdviceStatus)) {
                            _rtn.wMsgNo = 311;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Invalid Advice Status Code";
                            _isValid = false;
                        } else if (_rt.Advice_Req_Data == null) {
                            _rtn.wMsgNo = 310;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "CRM - Missing Advice_Req_Data";
                            _isValid = false;
                        }
                        if (_rt.TaskSheet_Data != null) {
                            foreach (SC_TaskSheetModel rc in _rt.TaskSheet_Data) {
                                if (!_tasksheetStatus.Contains(rc.wTaskSheetStatus)) {
                                    _rtn.wMsgNo = 313;
                                    _rtn.wSuccess = false;
                                    _rtn.wMsg += "CRM - Invalid Task Sheet Status Code";
                                    _isValid = false;
                                    break;
                                } else if (!_isYesNo.Contains(rc.wIsInhouse)) {
                                    _rtn.wMsgNo = 314;
                                    _rtn.wSuccess = false;
                                    _rtn.wMsg += "Invalid Y/N" + " - wIsInhouse";
                                    _isValid = false;
                                }
                            }
                        }
                    }
                    if (_isValid) {

                        List<SC_SetGrpAdviceAndReqResult> _resultLst = _webApiInfo.SC_SetGrpAdviceAndReq(_rt, ref __errNo, ref __errMsg);

                        if (__errNo != 0) {
                            _rtn.wMsgNo = __errNo ?? 999;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += __errMsg;
                            _isValid = false;
                            return _rtn;
                        } else {
                            if (_resultLst.Count > 0) {
                                foreach (SC_SetGrpAdviceAndReqResult _rc in _resultLst) {
                                    _rtn.data.Add(new SC_SetGrpAdviceReq_Data {
                                        wDataSetName = _rc.wDataSetName,
                                        wRefRowID = (long)_rc.wRefRowID,
                                        wResponseType = _rc.wResponseType
                                    });
                                }
                                _rtn.wMsgNo = 0;
                                _rtn.wSuccess = true;
                                _rtn.wMsg = "Success";
                            } else {
                                _rtn.wMsgNo = 20000012;
                                _rtn.wSuccess = false;
                                _rtn.wMsg = "Unexpected Error: No record return";
                            }
                        }

                    }
                } catch (Exception ex) {
                    _rtn.ThrowException(ex);
                }
                return _rtn;

            }
        }

        /// <summary>
        /// 3.2 Set Complaint And Follow (CRM) 投訴及跟進記錄
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [HttpPost]
        public SC_SetComplaintAndFollowRtn SetComplaintAndFollow(SC_SetComplaintAndFollowRt _rt) {
            {
                SC_SetComplaintAndFollowRtn _rtn = new SC_SetComplaintAndFollowRtn();
                string[] _status = new string[] { "CANCEL", "RESOLVED", "PROGRESS", "UNTREATED" };
                string[] _commonStatus = new string[] { "A", "T" };
                bool _isValid = true;
                try {
                    //checking parameters
                    if (_rt != null) {
                        if (_rt.Complaint_Data != null && _rt.Complaint_Data.Count > 1) {
                            _rtn.wMsgNo = 302;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "CRM - Not allow more than one row for Complaint_Data";
                            _isValid = false;
                        } else if (_rt.Complaint_Data != null && !_status.Contains(_rt.Complaint_Data.FirstOrDefault().wComplaintStatus)) {
                            _rtn.wMsgNo = 312;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Invalid Complaint Status Code";
                            _isValid = false;
                        } else if (_rt.Complaint_Data == null) {
                            _rtn.wMsgNo = 309;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "CRM - Missing Complaint_Data";
                            _isValid = false;
                        } else if (string.IsNullOrEmpty(_rt.Complaint_Data.FirstOrDefault().wReceivedDeptCd) && _rt.Complaint_Data.FirstOrDefault().wReceivedBy > 0) {
                            _rtn.wMsgNo = 323;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "CRM - Missing Received Department Code for Received Staff";
                            _isValid = false;
                        } else if (string.IsNullOrEmpty(_rt.Complaint_Data.FirstOrDefault().wComplainDeptCd) && _rt.Complaint_Data.FirstOrDefault().wComplainBy > 0) {
                            _rtn.wMsgNo = 324;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "CRM - Missing Complaint Department Code for Complaint Staff";
                            _isValid = false;
                        } else if (_rt.Follow_Data != null) {
                            foreach (SC_ComplaintFollowModel rc in _rt.Follow_Data) {
                                if (!_commonStatus.Contains(rc.wStatus)) {
                                    _rtn.wMsgNo = 315;
                                    _rtn.wSuccess = false;
                                    _rtn.wMsg += "Invalid A/T" + " - wStatus";
                                    _isValid = false;
                                    break;
                                } else if (string.IsNullOrEmpty(rc.wFollowDeptCd) && rc.wFollowBy > 0) {
                                    _rtn.wMsgNo = 325;
                                    _rtn.wSuccess = false;
                                    _rtn.wMsg += "CRM - Missing Follow up Department Code for Follow Staff";
                                    _isValid = false;
                                    break;
                                }
                            }
                        }
                    }

                    if (_isValid) {

                        List<SC_SetComplaintAndFollowResult> _resultLst = _webApiInfo.SC_SetComplaintAndFollow(_rt, ref __errNo, ref __errMsg);

                        if (__errNo != 0) {
                            _rtn.wMsgNo = __errNo ?? 999;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += __errMsg;
                            _isValid = false;
                            return _rtn;
                        } else {
                            if (_resultLst.Count > 0) {
                                foreach (SC_SetComplaintAndFollowResult _rc in _resultLst) {
                                    _rtn.data.Add(new SC_SetComplaintAndFollow_Data {
                                        wDataSetName = _rc.wDataSetName,
                                        wRefRowID = (long)_rc.wRefRowID,
                                        wResponseType = _rc.wResponseType
                                    });
                                }
                                _rtn.wMsgNo = 0;
                                _rtn.wSuccess = true;
                                _rtn.wMsg = "Success";
                            } else {
                                _rtn.wMsgNo = 20000012;
                                _rtn.wSuccess = false;
                                _rtn.wMsg = "Unexpected Error: No record return";
                            }
                        }

                    }
                } catch (Exception ex) {
                    _rtn.ThrowException(ex);
                }
                return _rtn;

            }
        }

        /// <summary>
        /// 3.3 狀元排名
        /// </summary>
        /// <param name="year_month"></param>
        /// <returns></returns>
        [HttpPost]
        public SC_GetCompPerformanceInfoRtn GetCompPerformanceInfo(string year_month) {
            SC_GetCompPerformanceInfoRtn _rtn = new SC_GetCompPerformanceInfoRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (string.IsNullOrEmpty(year_month)) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetCompPerformanceInfoResult> _Lst = _webApiInfo.GetCompPerformanceInfo(year_month);
                    if (_Lst != null) {
                        _rtn.wData = new List<SC_GetCompPerformanceInfoData>();
                        foreach (var item in _Lst) {
                            _rtn.wData.Add(new SC_GetCompPerformanceInfoData() {
                                wRowNum = item.wRowNum,
                                wRollTableCompNo = item.wRollTableCompNo,
                                wRollTableAmt = item.wRollTableAmt,
                                wRollTablePercent = item.wRollTablePercent,
                                wRoll_CCompNo = item.wRoll_CCompNo,
                                wRoll_CAmt = item.wRoll_CAmt,
                                wRoll_CPercent = item.wRoll_CPercent,
                                wDailyInPlaceTimeCompNo = item.wDailyInPlaceTimeCompNo,
                                wDailyInPlaceTimeAmt = item.wDailyInPlaceTimeAmt,
                                wDailyInPlaceTimePercent = item.wDailyInPlaceTimePercent,
                                wAvgWorkingHourCompNo = item.wAvgWorkingHourCompNo,
                                wAvgWorkingHourAmt = item.wAvgWorkingHourAmt,
                                wAvgWorkingHourPercent = item.wAvgWorkingHourPercent,
                                wAgentCntCompNo = item.wAgentCntCompNo,
                                wAgentCntAmt = item.wAgentCntAmt,
                                wAgentCntPercent = item.wAgentCntPercent,
                                wRollTranCntCompNo = item.wRollTranCntCompNo,
                                wRollTranCntAmt = item.wRollTranCntAmt,
                                wRollTranCntPercent = item.wRollTranCntPercent,
                                wWinLossCompNo = item.wWinLossCompNo,
                                wWinLossAmt = item.wWinLossAmt,
                                wWinLossPercent = item.wWinLossPercent,
                                wRollCNYCompNo = item.wRollCNYCompNo,
                                wRollCNYAmt = item.wRollCNYAmt,
                                wRollCNYPercent = item.wRollCNYPercent,
                                wAgentCntCNYCompNo = item.wAgentCntCNYCompNo,
                                wAgentCntCNYAmt = item.wAgentCntCNYAmt,
                                wAgentCntCNYPercent = item.wAgentCntCNYPercent,
                                wRollTranCntCNYCompNo = item.wRollTranCntCNYCompNo,
                                wRollTranCntCNYAmt = item.wRollTranCntCNYAmt,
                                wRollTranCntCNYPercent = item.wRollTranCntCNYPercent,
                                wBookingCntCompNo = item.wBookingCntCompNo,
                                wBookingCntAmt = item.wBookingCntAmt,
                                wBookingCntPercent = item.wBookingCntPercent
                            });
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        /// <summary>
        /// 3.4 各館 - 業績概要
        /// </summary>
        /// <param name="year_month"></param>
        /// <returns></returns>
        [HttpPost]
        public SC_GetCompPerformanceInfoOverviewRtn GetCompPerformanceInfoOverview(string year_month) {
            SC_GetCompPerformanceInfoOverviewRtn _rtn = new SC_GetCompPerformanceInfoOverviewRtn();
            bool _isValid = true;
            try {
                //checking parameters
                if (string.IsNullOrEmpty(year_month)) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetCompPerformanceInfoOverviewResult> _Lst = _webApiInfo.GetCompPerformanceInfoOverview(year_month);
                    if (_Lst != null) {
                        _rtn.wData = new List<SC_GetCompPerformanceInfoOverviewData>();
                        foreach (var item in _Lst) {
                            _rtn.wData.Add(new SC_GetCompPerformanceInfoOverviewData() {
                                wRowNum = item.wRowNum,
                                wCompNo = item.wCompNo,
                                wLocation = item.wLocation,
                                wRolling = item.wRolling,
                                wRollingLastMth = item.wRollingLastMth,
                                wRollingPercent = item.wRollingPercent,
                                wTargetAmt = item.wTargetAmt,
                                wWinLoss = item.wWinLoss,
                                wWinLossRatio = item.wWinLossRatio
                            });
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __errNo ?? 0;
                        _rtn.wMsg = __errMsg;
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        //-------------------------------------------------------------------------------------------------
        // 10.1 GetCaller Info
        //[HttpPost]
        //public SC_GetCallerInfoRtn GetCallerInfo(string pData) {
        //    SC_GetCallerInfoRtn _rtn = new SC_GetCallerInfoRtn();
        //    bool _isValid = true;
        //    try {

        //        SC_GetCallerInfoRt _rp = JsonConvert.DeserializeObject<SC_GetCallerInfoRt>(pData);

        //        //checking parameters
        //        if (_rp != null) {
        //            if (string.IsNullOrEmpty(_rp.pDialCode)) {
        //                _rtn.wMsgNo = 1;
        //                _rtn.wMsg += "Missing parameter: DialCode";
        //                _isValid = false;
        //            }
        //            if (string.IsNullOrEmpty(_rp.pTel)) {
        //                _rtn.wMsgNo = 2;
        //                _rtn.wMsg += "Missing parameter: Tel";
        //                _isValid = false;
        //            }

        //            if (string.IsNullOrEmpty(_rp.plicense_key)) {
        //                _rtn.wMsgNo = 3;
        //                _rtn.wMsg += "Missing parameter: license_key";
        //                _isValid = false;
        //            } else if (_rp.plicense_key != "21ed2f79-d060-4620-81c6-d4d84c0a317f") {
        //                _rtn.wMsgNo = 4;
        //                _rtn.wMsg += "license_key not match";
        //                _isValid = false;
        //            }
        //        } else if (_rp == null) {
        //            _rtn.wMsgNo = 3;
        //            _rtn.wMsg += "Missing All parameters;";
        //            _isValid = false;
        //        }
        //        if (_isValid) {
        //            List<SC_GetCallerInfoResult> _resultLst = _webApiInfo.SC_GetCallerInfo(_rp, ref __errNo, ref __errMsg);
        //            if (_resultLst != null && _resultLst.Count() > 0) {

        //                SC_GetCallerInfoResult _result = _resultLst.FirstOrDefault();
        //                _rtn.wAgentCodeIn = _result.wAgentCodeIn;
        //                _rtn.wAgentCode_Display = _result.wAgentCode_Display;
        //                _rtn.wAgentCode = _result.wAgentCode;
        //                _rtn.wCName = _result.wCName;
        //                _rtn.wNickName = _result.wNickName;
        //                _rtn.wMsgNo = __errNo ?? 0;
        //                _rtn.wMsg = __errMsg;
        //            } else {
        //                _rtn.wMsgNo = 998;
        //                _rtn.wMsg += "No Record";
        //            }
        //        }

        //    } catch (Exception ex) {
        //        _rtn.wMsgNo = 9999;
        //        _rtn.wMsg += ex.Message;
        //    }
        //    return _rtn;
        //}

        /// <summary>
        /// 4.1 Reset Agent Lock 解封轉賬IVR密碼錯三次功能
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [HttpPost]
        public SC_SetResetAgentLockRtn SetResetAgentLock(string pData) {
            {

                bool _isValid = true;

                SC_SetResetAgentLockRt _rt = JsonConvert.DeserializeObject<SC_SetResetAgentLockRt>(pData);

                SC_SetResetAgentLockRtn _rtn = new SC_SetResetAgentLockRtn();
                try {
                    //checking parameters
                    if (_rt != null) {
                        if (string.IsNullOrEmpty(_rt.agent_codein)) {
                            _rtn.wMsgNo = 301;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Missing parameter: agent_codein";
                            _isValid = false;
                        }
                    }
                    if (_isValid) {

                        SC_SetResetAgentLockResult _resultLst = _webApiInfo.SC_SetResetAgentLock(_rt.agent_codein, _rt.agent_codein_auth, ref __errNo, ref __errMsg);

                        if (__errNo != 0) {
                            _rtn.wMsgNo = __errNo ?? 999;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += __errMsg;
                            _isValid = false;
                            return _rtn;
                        } else {

                            _rtn.wMsgNo = 0;
                            _rtn.wSuccess = true;
                            _rtn.wMsg = "Success";

                        }

                    }
                } catch (Exception ex) {
                    _rtn.ThrowException(ex);
                }
                return _rtn;

            }
        }

        [HttpPost]
        public SC_SetResetAgentLockRtn SetResetAgentLockV2(SC_SetResetAgentLockRt rt) {
            {

                bool _isValid = true;

                //SC_SetResetAgentLockRt _rt = JsonConvert.DeserializeObject<SC_SetResetAgentLockRt>(pData);

                SC_SetResetAgentLockRtn _rtn = new SC_SetResetAgentLockRtn();
                try {
                    //checking parameters
                    if (rt != null) {
                        if (string.IsNullOrEmpty(rt.agent_codein)) {
                            _rtn.wMsgNo = 301;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Missing parameter: agent_codein";
                            _isValid = false;
                        }
                    }
                    if (_isValid) {

                        SC_SetResetAgentLockResult _resultLst = _webApiInfo.SC_SetResetAgentLock(rt.agent_codein, rt.agent_codein_auth, ref __errNo, ref __errMsg);

                        if (__errNo != 0) {
                            _rtn.wMsgNo = __errNo ?? 999;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += __errMsg;
                            _isValid = false;
                            return _rtn;
                        } else {

                            _rtn.wMsgNo = 0;
                            _rtn.wSuccess = true;
                            _rtn.wMsg = "Success";

                        }

                    }
                } catch (Exception ex) {
                    _rtn.ThrowException(ex);
                }
                return _rtn;

            }
        }

        /// <summary>
        /// 4.1 Sync Expense SUNTrip / SunTravel 用佣金 / 積分去扣數
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [HttpPost]
        public SyncExpenseRtn SyncExpense([FromBody] SyncExpenseRt pRt) {
            SyncExpenseRtn _rp = new SyncExpenseRtn();
            long? _rtnRowId = 0;
            int? _rtnErrCd = 0;
            string _rtnMsg = string.Empty;


            if (string.IsNullOrEmpty(pRt.agentCodeIn)) {
                _rp.wMsgNo = 1000;
                _rp.wSuccess = false;
                _rp.wMsg = "ERR_REQUIRED_ATTR_MISSING";
            } else if (Request.RequestUri.ToString().Contains("/SyncExpense/") && pRt.operation == OPERATION.INSERT) {
                _rp.wMsgNo = 1001;
                _rp.wSuccess = false;
                _rp.wMsg = "UNAUTHORIZED_INSERT";
            } else {
                try {
                    using (ApiSCDataContext _dc = new ApiSCDataContext(__cs)) {
                        _dc.SC_SetExpTran(pRt.acsRowId, pRt.referenceNo, pRt.voucherNo, pRt.compNo, pRt.agentCodeIn, pRt.customerName, pRt.debitDate, pRt.expenseDatetime, pRt.type.ToString(), pRt.unit, pRt.unitPrice, pRt.debitAmount, pRt.expenseAmount, pRt.remark, pRt.expCategory.ToString(), pRt.dataSource, pRt.operation.ToString(), pRt.acsRefundRid, pRt.shopName, pRt.productDetail, pRt.currCode?.ToString(), (char)pRt.expType, ref _rtnRowId, ref _rtnErrCd, ref _rtnMsg);
                    }

                    if (_rtnErrCd == 0) {
                        _rp.wMsgNo = 0;
                        _rp.wSuccess = true;
                        _rp.wMsg = "SUCCESS";
                        _rp.wAcsRowId = _rtnRowId ?? 0;
                    } else {
                        throw new Exception(_rtnMsg);
                    }
                } catch (Exception _ex) {
                    _rp.wMsgNo = _rtnErrCd ?? 999;
                    _rp.wSuccess = false;
                    _rp.wMsg = _ex.Message;
                    _rp.wAcsRowId = 0;
                }
            }
            return _rp;
        }

        [HttpPost]
        public SC_GetAgentTelLstRp GetAgentTelLst([FromBody] SC_GetAgentTelLstRt pRt) {
            SC_GetAgentTelLstRp _rp = new SC_GetAgentTelLstRp();
            _rp.wList = new List<AgentTelInfo>();

            List<SC_GetAgentTelLstResult> _lst = new List<SC_GetAgentTelLstResult>();
            int? _rtnErrCd = 0;
            string _rtnMsg = string.Empty;
            string _previousAgentCodeIn = "";

            if (string.IsNullOrEmpty(pRt.pADAccount)) {
                _rp.wMsgNo = 1000;
                _rp.wSuccess = false;
                _rp.wMsg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (ApiSCDataContext _dc = new ApiSCDataContext(__cs)) {
                        _lst = _dc.SC_GetAgentTelLst(pRt.pADAccount).ToList();
                    }
                    foreach (var item in _lst) {
                        if (_previousAgentCodeIn != item.wAgentCodeIn) {
                            _previousAgentCodeIn = item.wAgentCodeIn;
                            _rp.wList.Add(new AgentTelInfo {
                                wAgentCodeIn = item.wAgentCodeIn,
                                wAgentCode_Display = item.wAgentCode_Display,
                                wCName = item.wCName,
                                wNickname = item.wNickName,
                                wIsMDBoss = item.wIsMDBoss,
                                wTelList = new List<TelInfo> { new TelInfo { wDialCode = item.wDialCode, wTel = item.wTel } }
                            });
                        } else {
                            _rp.wList.Where(w => w.wAgentCodeIn == item.wAgentCodeIn).FirstOrDefault().wTelList.Add(new TelInfo { wDialCode = item.wDialCode, wTel = item.wTel });
                        }
                    }

                    if (_rtnErrCd == 0) {
                        _rp.wMsgNo = 0;
                        _rp.wSuccess = true;
                        _rp.wMsg = "SUCCESS";
                    } else {
                        throw new Exception(_rtnMsg);
                    }
                } catch (Exception _ex) {
                    _rp.wMsgNo = _rtnErrCd ?? 999;
                    _rp.wSuccess = false;
                    _rp.wMsg = _ex.Message;
                }
            }
            return _rp;
        }


        /// <summary>
        /// 10.0 GetBTMRequest
        /// </summary>
        /// <param name="pData"></param>
        /// <returns></returns>
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        [HttpPost]
        public JsonResult<GetBTMRequestData> GetBTMRequest(SC_GetBTMRequestRt pRt) {
            List<SC_GetBTMRequestResult> _lst = new List<SC_GetBTMRequestResult>();
            GetBTMRequestData _rtn = new GetBTMRequestData();


            if (!string.IsNullOrEmpty(pRt.ptoken) && pRt.pRequestID != null) {


                using (ApiSCDataContext _dc = new ApiSCDataContext(__cs)) {
                    _lst = _dc.SC_GetBTMRequest(pRt.pRequestID).ToList();
                }

                //Let wQRString to be byte array: AGENT_CODE | Card Code | AGENT_NAME || BTM_CARD_NO || Request Datetime || agentCodeIn
                try {

                    string[] parameters = Func.DecryptAgentQRCode(pRt.ptoken);

                    if (parameters.Count() < 5) {
                        _rtn.wMsgNo = 20000020;
                        _rtn.wSuccess = false;
                        _rtn.wMsg = "Missing parameter";
                    } else {
                        DateTime createdDateTime = DateTime.UtcNow.AddDays(-1000);

                        if (!string.IsNullOrEmpty(parameters[3])) {
                            createdDateTime = Convert.ToDateTime(parameters[3]);
                        }

                        if (createdDateTime.AddMinutes(5) < DateTime.UtcNow.AddHours(8)) {
                            _rtn.wMsgNo = 20002001;
                            _rtn.wSuccess = false;
                            _rtn.wMsg = "token expired";
                        } else if (string.IsNullOrEmpty(parameters[4])) {
                            _rtn.wMsgNo = 20002002;
                            _rtn.wSuccess = false;
                            _rtn.wMsg = "Missing AgentCodeIn";
                        } else if (_lst.Count() == 0) {
                            _rtn.wMsgNo = 20000011;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "RequestID Not Found";
                        } else {
                            SetRequest _requestQueryData = JsonConvert.DeserializeObject<SetRequest>(_lst.FirstOrDefault().wQueryStr);

                            if (_requestQueryData.agentcodein != parameters[4] && _requestQueryData.agentcodein_auth != parameters[4]) {
                                _rtn.wMsgNo = 20000019;
                                _rtn.wSuccess = false;
                                _rtn.wMsg += "Request Agent Not Match";
                            } else {
                                _rtn.wAmount = _requestQueryData.BTM_SubmitExpense_Data.Sum(s => s.amount);
                                _rtn.wCurrCode = _requestQueryData.BTM_SubmitExpense_Data.FirstOrDefault().currency;
                                _rtn.wSuccess = true;
                                _rtn.wMsgNo = 0;
                                _rtn.wMsg = "";
                            }
                        }
                    }

                } catch (Exception ex) {

                    _rtn.wMsgNo = 20000020;
                    _rtn.wSuccess = false;
                    _rtn.wMsg = "Missing parameter";
                }


            } else {
                _rtn.wMsgNo = 20000020;
                _rtn.wSuccess = false;
                _rtn.wMsg = "Missing parameter";
            }


            return Json(_rtn);


        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(ConstantString.STR_AMT_FORMAT);
        }
        public static string GetHash(string input) {
            return string.Join("", (new SHA1Managed().ComputeHash(Encoding.UTF8.GetBytes(input))).Select(x => x.ToString("X2")).ToArray()).ToLower();
        }

        /// <summary>
        /// 11.1 GetCompanyListV2
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [HttpPost]
        public JsonResult<SC_GetCompanyLstV2Rp> GetCompanyListV2(SC_GetCompanyLstV2Rt pRt) {
            var _rp = new SC_GetCompanyLstV2Rp() {
                wMsgNo = 0,
                wSuccess = true,
                wMsg = "OK"
            };

            try {
                using (var _dc = new ApiSCDataContext(__cs)) {
                    var _lst = _dc.SC_GetCompanyLstV2(pRt?.pIPAddress, pRt?.pLongitude, pRt?.pLatitude, "zh-TW").ToList();

                    _rp.wLst = _lst.Select(item => new CompanyData {
                        wCompNo = item.wCompNo,
                        wName = item.wName,
                        wSortSeq = item.wSortSeq,
                        wMatchIP = item.wMatchIP,
                        wMatchGPS = item.wMatchGPS
                    }).ToArray();
                }
            } catch (Exception e) {
                _rp.wMsgNo = 999;
                _rp.wSuccess = false;
                _rp.wMsg = e.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<SC_GetCustomerLstRp> GetCustomerList(SC_GetCustomerLstRt pRt) {
            var _rp = new SC_GetCustomerLstRp() {
                wMsgNo = 0,
                wSuccess = true,
                wMsg = "OK"
            };

            try {
                using (var _dc = new ApiSCDataContext(__cs)) {
                    var _lst = _dc.SC_GetCustomerLst(pRt?.pAgentCodeIn, "zh-TW").ToList();

                    _rp.wLst = _lst.Select(item => new CustomerData {
                        RowID = item.RowID,
                        wType = item.wType,
                        wName = item.wName,
                        wNickName = item.wNickName,
                        wIdentity = item.wIdentity
                    }).ToArray();
                }
            } catch (Exception e) {
                _rp.wMsgNo = 999;
                _rp.wSuccess = false;
                _rp.wMsg = e.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public SC_GetAgentInfo GetAgentInfo(SC_GetAgentInfoRt pData) {
            SC_GetAgentInfo _rtn = new SC_GetAgentInfo();
            try {
                SC_GetAgentIVRResult _ivr = _webApiInfo.SC_GetAgentIVR(pData.AgentCodeIn);
                _rtn.AgentCName = _ivr.wCName;
                _rtn.AgentCode = _ivr.wAgentCode;
                _rtn.wSuccess = true;
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public SetApiAuthLogRp SetApiAuthLog(SetApiAuthLogRt pData) {
            SetApiAuthLogRp _rp = new SetApiAuthLogRp();

            int? _tmpErrCode = 0;
            string _tmpErrMsg = "";

            try {
                List<SetApiAuthLogResult> _log = _webApiInfo.SetApiAuthLog(pData.RequestID, pData.ProcessID, pData.QueryStr, ref _tmpErrCode, ref _tmpErrMsg);

                _rp.wMsgNo = 0;
                _rp.wSuccess = true;
                _rp.wMsg = "SUCCESS";
            } catch (Exception _ex) {
                _rp.wMsgNo = _tmpErrCode ?? 999;
                _rp.wSuccess = false;
                _rp.wMsg = _ex.Message;
            }
            return _rp;
        }

        /// <summary>
        /// 2.12 SUN_GetAllowTransferLocation    
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [HttpPost]
        public SUN_GetAllowTransferLocationRp SUN_GetAllowTransferLocation(SUN_GetAllowTransferLocationRt pRt) {
            string _rtnMsg = string.Empty;
            SUN_GetAllowTransferLocationRp _rtn = new SUN_GetAllowTransferLocationRp();
            try {
                List<SUN_GetAllowTransferLocationResult> _rs = _webApiInfo.SUN_GetAllowTransferLocation(pRt.wAgentCodeIn, pRt.wCurrCode, ref _rtnMsg);
                _rtn.wMsg = _rtnMsg;
                if (_rtnMsg != "OK") {
                    _rtn.wMsgNo = 999;
                } else {
                    _rtn.wSuccess = true;
                    _rtn.wMsgNo = 0;
                    _rtn.wLst = _rs;
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        /// <summary>
        /// 2.11 SUN_GetTransferPreview
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [HttpPost]
        public SUN_GetTransferPreviewRp SUN_GetTransferPreview(SetRequest pRt) {
            string _rtnMsg = string.Empty;
            int? _rtnCode = 0;
            SUN_GetTransferPreviewRp _rtn = new SUN_GetTransferPreviewRp();
            try {

                string _SunAppsUpdateBy;
                _SunAppsUpdateBy = _webApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "SUNAPP_USER_RID" }, ref __errMsg).Select(s => s.wValue).FirstOrDefault();

                if (string.IsNullOrEmpty(_SunAppsUpdateBy)) {
                    _SunAppsUpdateBy = "100000001";
                }


                List<SUNAppTransferModel> _fromData = new List<SUNAppTransferModel>();
                List<SUNAppTransferModel> _toData = new List<SUNAppTransferModel>();

                foreach (var item in pRt.SUN_SetTransferCentre_Data) {


                    _fromData.Add(new SUNAppTransferModel() {
                        wAgentCodeIn = item.wAgentCodeIn,
                        wAgentCodeIn_Auth = item.wAgentCodeIn_auth,
                        wCName = item.wCName,
                        wCName_Auth = string.IsNullOrEmpty(item.wCName_auth) ? item.wCName : item.wCName_auth,
                        wAmount = item.wAmount,
                        wCurrCode = item.wCurrCode,
                        wUpdBy = long.Parse(_SunAppsUpdateBy),
                        wAuthby = long.Parse(_SunAppsUpdateBy),
                    });

                    foreach (var Subitem in item.Sub_Data) {

                        _toData.Add(new SUNAppTransferModel() {
                            wAgentCodeIn = Subitem.wAgentCodeIn,
                            wCName = Subitem.wCName,
                            wAmount = Subitem.wAmount,
                            wCurrCode = Subitem.wCurrCode,
                            wLocation = Subitem.wLocation
                        });

                    }
                }


                List<SUN_GetTransferPreviewResult> _rs = _webApiInfo.SUN_GetTransferPreview(new SUN_SetTransferCentreRt() {
                    pLicense_Key = pRt.license_key,
                    pTransferModel_FM = _fromData,
                    pTransferModel_TO = _toData
                }, ref _rtnCode, ref _rtnMsg);

                _rtn.wMsg = _rtnMsg;
                if (_rtnCode == 0) {
                    _rtn.wSuccess = true;
                    _rtn.wLst = _rs;
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        [HttpPost]
        public WsMsg SC_PrintQRCode_Pit(SC_PrintQRCode_PitRt pRt) {
            WsMsg _rtn = new WsMsg() { wSuccess = true };

            try {

                SC_GetDeviceListRt _rt = new SC_GetDeviceListRt() { pCageCodeIn = pRt.pCageCodeIn, pUsageType = "PITQR", pStatus = 'A' };
                List<SC_GetDeviceListResult> _device_lst = _webApiInfo.SC_GetDeviceList(_rt);

                if (_device_lst.Count() > 0) {

                    QRCode _qrCode = Utils.StringToQRCode(pRt.pQRStr);
                    string PrintText = "";

                    PrintDocument p = new PrintDocument();

                    PrinterSettings printer = new PrinterSettings();
                    printer.PrinterName = _device_lst.FirstOrDefault().wDeviceID;


                    int logo_Header_width = 270;
                    int logo_Header_height = 99;

                    int logo_width = 24;
                    int logo_height = 24;

                    Bitmap OrgHeadericons = (Bitmap)new Bitmap(Properties.Resources.SC_logo_L_600x220);
                    Bitmap Headericons = new Bitmap(OrgHeadericons, new System.Drawing.Size(logo_Header_width, logo_Header_height));
                    Bitmap Orgicons = (Bitmap)new Bitmap(Properties.Resources.SC_logo_24x24_w);
                    Bitmap icons = new Bitmap(Orgicons, new System.Drawing.Size(logo_width, logo_height));

                    var bitmapImg = _qrCode.GetGraphic(3);

                    //DEMO
                    //if (string.IsNullOrEmpty(pRt.pAgentCode)) {
                    //    pRt.pAgentCode = "AA9999";
                    //}
                    //if (string.IsNullOrEmpty(pRt.pAgentCName)) {
                    //    pRt.pAgentCName = "陳大文";
                    //}

                    string PrintTextHeader = "戶口交易申請";
                    PrintText += "\r\n戶口 : " + pRt.pAgentCode + "\r\n";
                    PrintText += "戶口姓名 : " + pRt.pAgentCName;
                    float printHeigh = 0;
                    

                    p.PrintPage += delegate (object sender1, PrintPageEventArgs e1) {

                        float printablearea_width = p.DefaultPageSettings.PrintableArea.Width;
                        float printablearea_height = p.DefaultPageSettings.PrintableArea.Height;

                        //改為用PRINTER 出HEADER LOGO
                        e1.Graphics.DrawImage(Headericons, new PointF(((printablearea_width - logo_Header_width) / 2), printHeigh));
                        e1.Graphics.DrawImage(Headericons, new PointF(0, printHeigh));
                        printHeigh += logo_Header_height + 10;


                        var sizeH = e1.Graphics.MeasureString(PrintTextHeader, new Font("Microsoft JhengHei UI", 14, FontStyle.Bold));
                        e1.Graphics.DrawString(PrintTextHeader, new Font("Microsoft JhengHei UI", 14, FontStyle.Bold), new SolidBrush(System.Drawing.Color.Black)
                            //左邊
                            //, new RectangleF(8, printHeigh, printablearea_width, printablearea_height));
                            //置中
                            , new RectangleF(((printablearea_width - sizeH.Width) / 2), printHeigh, printablearea_width, printablearea_height));
                        printHeigh += (sizeH.IsEmpty ? 0 : sizeH.Height);

                        var sizeF = e1.Graphics.MeasureString(PrintText, new Font("Microsoft JhengHei UI", 10, FontStyle.Bold));
                        e1.Graphics.DrawString(PrintText, new Font("Microsoft JhengHei UI", 10, FontStyle.Bold), new SolidBrush(System.Drawing.Color.Black)
                            //左邊
                            //, new RectangleF(10, printHeigh, printablearea_width, printablearea_height));
                            //置中
                            , new RectangleF(((printablearea_width - sizeF.Width) / 2), printHeigh, printablearea_width, printablearea_height));
                        printHeigh += (sizeF.IsEmpty ? 0 : sizeF.Height);


                        //左邊
                        //e1.Graphics.DrawImage(bitmapImg, new PointF(0, printHeigh));
                        //e1.Graphics.DrawImage(icons, new PointF((bitmapImg.Width + 8 - logo_width) / 2, ((bitmapImg.Height + 8 - logo_height) / 2) + (int)(printHeigh)));

                        //置中
                        e1.Graphics.DrawImage(bitmapImg, new PointF(((printablearea_width - 8 - bitmapImg.Width) / 2), printHeigh));
                        e1.Graphics.DrawImage(icons, new PointF((printablearea_width - logo_width) / 2, ((bitmapImg.Height + 8 - logo_height) / 2) + (int)(printHeigh)));


                        //var sizeF = e1.Graphics.MeasureString(PrintText, new Font("Noto Sans S Chinese Light", 7));

                        //e1.Graphics.DrawString(PrintText, new Font("Noto Sans S Chinese Light", 7), new SolidBrush(System.Drawing.Color.Black), new RectangleF(0, 0, p.DefaultPageSettings.PrintableArea.Width, p.DefaultPageSettings.PrintableArea.Height));
                        ////var bitmapImg = _qrCode.GetGraphic(3, System.Drawing.Color.Black, System.Drawing.Color.White, (Bitmap)new Bitmap(Properties.Resources.SC_logo_24X24_2), 20, 1, true);
                        ////var bitmapImg = _qrCode.GetGraphic(3);

                        //e1.Graphics.DrawImage(bitmapImg, new PointF(0, sizeF.IsEmpty ? 0 : sizeF.Height));
                        //e1.Graphics.DrawImage(icons, new System.Drawing.Point((bitmapImg.Width + 7 - 24) / 2, (bitmapImg.Height + 7 - 24) / 2));

                        ////e1.Graphics.DrawImage(bitmapImg, new PointF(0, sizeF.IsEmpty ? 0 : sizeF.Height));
                    };


                    if (printer.IsValid) {
                        p.PrinterSettings = printer;
                        p.Print();

                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsg = "Cannot connect to Printer";
                    }
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg = "Printer not set";
                }

            } catch (Exception ex) {
                _rtn.wSuccess = false;
                _rtn.wMsg = ex.Message;
            }

            return _rtn;

        }

        //SUNPOS--------------------------------------------------------------------------------------------------------------
        [HttpPost]
        public JsonResult<SC_GetAgentInfoByQRRp> GetAgentInfoByQR([FromBody] GetAgentInfoByQRRt _pRt) {
            //Let wQRString to be byte array: AGENT_CODE | Card Code | AGENT_NAME || BTM_CARD_NO || Request Datetime || agentCodeIn
            string[] parameters = Func.DecryptAgentQRCode(_pRt.wQRString);

            DateTime createdDateTime = DateTime.UtcNow.AddDays(-10);

            if (!string.IsNullOrEmpty(parameters[3])) {
                createdDateTime = Convert.ToDateTime(parameters[3]);
            }


            SC_GetAgentInfoByQRRp _rtn = new SC_GetAgentInfoByQRRp();

            if (_pRt == null || !ModelState.IsValid) {
                _rtn.wCode = 0;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
                _rtn.wMsgNo = 0;
                _rtn.wMsg = "ERR_REQUIRED_ATTR_MISSING";

            } else {
                try {
                    if (createdDateTime.AddMinutes(1000) < DateTime.UtcNow.AddHours(8)) {
                        _rtn.wCode = 20002001;
                        _rtn.wMessage = "QR code expired";
                        _rtn.wMsgNo = 20002001;
                        _rtn.wMsg = "QR code expired";
                    } else if (string.IsNullOrEmpty(parameters[4])) {
                        _rtn.wCode = 20002002;
                        _rtn.wMessage = "Missing AgentCodeIn";
                        _rtn.wMsgNo = 20002002;
                        _rtn.wMsg = "Missing AgentCodeIn";
                    } else {
                        using (ApiSCDataContext _dc = new ApiSCDataContext(__cs_API)) {
                            List<SUNPOS_GetAgentInfoByQRResult> _lst = _dc.SUNPOS_GetAgentInfoByQR(long.Parse(parameters[4])).ToList();//use agent code to search agent info
                            if (_lst != null && _lst.Count() > 0) {
                                SUNPOS_GetAgentInfoByQRResult _result = new SUNPOS_GetAgentInfoByQRResult();
                                _result = _lst.FirstOrDefault();

                                _rtn.wAgentCodeIn = _result.wAgentCodeIn;
                                _rtn.wAgentCodeIn_Auth = _result.wAgentCodeIn_Auth;
                                _rtn.wAgentCode = _result.wAgentCode;
                                _rtn.wIdentity = _result.wType;
                                _rtn.wAgentName = _result.wCName;
                                _rtn.wAuSunTrip = _result.wAuSunTrip;
                                _rtn.wAuShopping = _result.wAuShopping;
                                _rtn.wAuRest = _result.wAuRest;
                                _rtn.wOutLine = _result.wOutLine;
                                _rtn.wIVRLocked = _result.wIVRLocked;
                                _rtn.wCode = 0;
                                _rtn.wMessage = "Success";
                            } else {
                                _rtn.wCode = 20002003;
                                _rtn.wMessage = "Fail to find the agent";
                            }
                        }

                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("GetAgentInfoByQR", _ex);
                    _rtn.wCode = 999;
                    _rtn.wMessage = _ex.Message;
                }
            }

            return Json(_rtn);
        }

        [HttpPost]
        public JsonResult<SC_CheckExpenseRp> CheckExpense([FromBody] SC_CheckExpenseRt pRt) {

            SC_CheckExpenseRp _rtn = new SC_CheckExpenseRp();
            //_rtn.wDatetime = DateTime.UtcNow;
            if (pRt == null || !ModelState.IsValid) {
                _rtn.wCode = 0;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";

            } else {
                try {
                    using (ApiSCDataContext _dc = new ApiSCDataContext(__cs_API)) {
                        var result = _dc.SUNPOS_GetCheckExpense(pRt.wRequestId).FirstOrDefault();//use agent code to search agent info
                        //to be define
                        if (result != null) {
                            switch (result.wProcessID) {
                                case "RESPONSE_SUCCESS":
                                    _rtn.wCode = 1;
                                    _rtn.wMessage = "Success";
                                    break;
                                case "RESPONSE_ERROR":
                                    _rtn.wCode = 0;
                                    _rtn.wMessage = "Error";
                                    break;
                                case "REQUEST_CHECKING":
                                    _rtn.wCode = 1000;
                                    _rtn.wMessage = Lang.txtRequestChecking;
                                    break;
                                //to be further determine.
                                case "RESPONSE_FAIL":
                                    _rtn.wCode = 2000;
                                    _rtn.wMessage = Lang.txtNotEnoughPoint;
                                    break;
                            }
                            if (result.wQueryStr != null) {
                                var data = (JObject)JsonConvert.DeserializeObject(result.wQueryStr);
                                if (data != null)
                                    _rtn.wDetail = data.SelectToken("BTM_SubmitExpense_Data").ToObject<CheckExpenseDetail[]>();
                            }
                        } else {
                            _rtn.wCode = 20000011;
                            _rtn.wMessage = "RequestID Not Found";
                        }
                    }

                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("CheckExpense", _ex);
                    _rtn.wCode = 999;
                    _rtn.wMessage = _ex.Message;
                }
            }

            return Json(_rtn);
        }

        [HttpPost]
        public JsonResult<SC_CheckAgentPointRp> CheckAgentPoint([FromBody] SC_CheckAgentPointRt pRt) {

            SC_CheckAgentPointRp _rtn = new SC_CheckAgentPointRp();
            //_rtn.wDatetime = DateTime.UtcNow;
            if (pRt == null || !ModelState.IsValid || string.IsNullOrEmpty(pRt.wAgentCodeIn)) {
                _rtn.wCode = 0;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
                _rtn.wMsgNo = 0;
                _rtn.wMsg = "ERR_REQUIRED_ATTR_MISSING";

            } else {
                try {
                    string _yearMth = DateTime.Now.ToString("yyyyMM");
                    int? _code = 0;
                    string _msg = "";
                    decimal pFxRate_HKD = 1;
                    decimal pFxRate_CNY = 1;
                    decimal pFxRate_PHP = 1;
                    decimal pFxRate_AUD = 1;
                    decimal pFxRate_KRW = 1;
                    decimal pFxRate_USD = 1;

                    using (ApiSCDataContext _dc = new ApiSCDataContext(__cs_API)) {
                        List<GetMthEndCurrListResult> _currList = new List<GetMthEndCurrListResult>();
                        _currList = _dc.GetMthEndCurrList(_yearMth).ToList();
                        if (_currList != null) {
                            pFxRate_HKD = _currList.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_CNY = _currList.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_PHP = _currList.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_AUD = _currList.Where(x => x.wCurrCode == "AUD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_KRW = _currList.Where(x => x.wCurrCode == "KRW" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_USD = _currList.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                        }

                        List<GetAgentPointExp_V2Result> _AgentPointExp_V2Result = new List<GetAgentPointExp_V2Result>();
                        _AgentPointExp_V2Result = _dc.GetAgentPointExp_V2(_yearMth, pRt.wAgentCodeIn, "", ref _code, ref _msg).ToList();

                        _rtn.wOutstandingPoints =
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD);

                        decimal _totalNonSharePoint =
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD);

                        //OP#23539,消費計算機的問題，如果永利分Column的總數為負數，才需要加到餘額，否則不需要加
                        if (_totalNonSharePoint < 0) {
                            _rtn.wOutstandingPoints = _rtn.wOutstandingPoints + _totalNonSharePoint;
                        }

                        //OP#23539,消費計算機的問題,積分餘額為負數的時候，不需要改變積分餘額的數，改的是購物餘額，詳情看OP#18807
                        //if (_rtn.wOutstandingPoints < 0)
                        //    _rtn.wOutstandingPoints *= 0.8m;   //2018-08-29 OP#18807,當有剔卡外消費且積分餘額為負數時，需 *0.8

                        if (_rtn.wOutstandingPoints >= 0) {
                            _rtn.wOutstandingShoping = _rtn.wOutstandingPoints * 0.8m;   //2018-08-29 OP#18807,當積分餘額為正數時，需 *0.8
                        } else {
                            _rtn.wOutstandingShoping = _rtn.wOutstandingPoints;
                        }

                        //OP#37124, [新會籍] 手機Apps查數易上QR code 消費
                        decimal _aentCardLimit = 0;
                        _aentCardLimit = _dc.BTM_GetAgentCardLimit(pRt.wAgentCodeIn).FirstOrDefault().wAgentCardLimitAmt ?? 0;

                        _rtn.wOutstandingPoints = _rtn.wOutstandingPoints + _aentCardLimit;
                        _rtn.wOutstandingShoping = _rtn.wOutstandingShoping + _aentCardLimit;

                        if (_code == 0) {
                            _rtn.wCode = _code ?? 0;
                            _rtn.wMessage = "";
                        }
                    }

                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("CheckExpense", _ex);
                    _rtn.wCode = 999;
                    _rtn.wMessage = _ex.Message;
                }
            }

            return Json(_rtn);
        }

        /// <summary>
        /// 12.11 SUNPOS_GetAgentInfoByQR  
        /// OP#39743,SUNPOS API,參考 GetAgentInfoByQR
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [HttpPost]
        public JsonResult<SUNPOS_GetAgentInfoByQRRp> SUNPOS_GetAgentInfoByQR([FromBody] SUNPOS_GetAgentInfoByQRRt _pRt) {
            SUNPOS_GetAgentInfoByQRRp _rtn = new SUNPOS_GetAgentInfoByQRRp();

            if (_pRt == null || !ModelState.IsValid || string.IsNullOrEmpty(_pRt.wQRString)) {
                _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _rtn.wMsg = SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    DateTime _createdDateTime = DateTime.UtcNow.AddDays(-10);
                    long _agentCodeIn = -1;

                    try {
                        //Let wQRString to be byte array: AGENT_CODE || AGENT_NAME || BTM_CARD_NO || REQUEST_DATETIME || AGENTCODEIN || DEVICE_ID || SYS_SOURCE
                        string[] _parameters = Func.DecryptAgentQRCode(_pRt.wQRString);

                        if (_parameters != null && _parameters.Count() > 3 && !string.IsNullOrEmpty(_parameters[3])) {
                            _createdDateTime = Convert.ToDateTime(_parameters[3]);
                        }

                        if (_parameters != null && _parameters.Count() > 4 && !string.IsNullOrEmpty(_parameters[4])) {
                            _agentCodeIn = long.Parse(_parameters[4]);
                        }
                    } catch {
                        _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_PARAM_FORMAT;
                        _rtn.wMsg = SUNPOSErrorCode.ERR_PARAM_FORMAT.ToString();
                    }

                    if (_rtn.wMsgNo == 0) {
                        if (_createdDateTime.AddMinutes(1000) < DateTime.UtcNow.AddHours(8)) {
                            _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_QR_CODE_EXPIRED;
                            _rtn.wMsg = SUNPOSErrorCode.ERR_QR_CODE_EXPIRED.ToString();
                        } else if (_agentCodeIn <= 0) {
                            _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_AGENTCODEIN_MISSING;
                            _rtn.wMsg = SUNPOSErrorCode.ERR_AGENTCODEIN_MISSING.ToString();
                        } else {
                            using (ApiSCDataContext _dc = new ApiSCDataContext(__cs_API)) {
                                List<SUNPOS_GetAgentInfoByQRResult> _lst = _dc.SUNPOS_GetAgentInfoByQR(_agentCodeIn).ToList();//use agent code to search agent info
                                if (_lst != null && _lst.Count() > 0) {
                                    SUNPOS_GetAgentInfoByQRResult _result = new SUNPOS_GetAgentInfoByQRResult();
                                    _result = _lst.FirstOrDefault();

                                    _rtn.wAgentCodeIn = _result.wAgentCodeIn;
                                    _rtn.wAgentCodeIn_Auth = _result.wAgentCodeIn_Auth;
                                    _rtn.wAgentCode = _result.wAgentCode;
                                    _rtn.wIdentity = _result.wType;
                                    _rtn.wAgentName = _result.wCName;
                                    _rtn.wAuSunTrip = _result.wAuSunTrip;
                                    _rtn.wAuShopping = _result.wAuShopping;
                                    _rtn.wAuRest = _result.wAuRest;
                                    _rtn.wOutLine = _result.wOutLine;
                                    _rtn.wIVRLocked = _result.wIVRLocked;
                                } else {
                                    _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_AGENT_NOT_FOUND;
                                    _rtn.wMsg = SUNPOSErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                                }
                            }

                        }
                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("SUNPOS_GetAgentInfoByQR", _ex);
                    _rtn.ThrowException(_ex);
                }
            }

            return Json(_rtn);
        }

        /// <summary>
        /// 12.12 SUNPOS_CheckExpense
        /// OP#39743,SUNPOS API,參考 CheckExpense
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [HttpPost]
        public JsonResult<SUNPOS_CheckExpenseRp> SUNPOS_CheckExpense([FromBody] SUNPOS_CheckExpenseRt pRt) {
            SUNPOS_CheckExpenseRp _rtn = new SUNPOS_CheckExpenseRp();

            if (pRt == null || !ModelState.IsValid || pRt.wRequestId <= 0) {
                _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _rtn.wMsg = SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (ApiSCDataContext _dc = new ApiSCDataContext(__cs_API)) {
                        SUNPOS_GetCheckExpenseResult result = _dc.SUNPOS_GetCheckExpense(pRt.wRequestId).FirstOrDefault();//use agent code to search agent info

                        if (result != null) {
                            switch (result.wProcessID) {
                                case "RESPONSE_ERROR":
                                    _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_RESPONSE_ERROR;
                                    _rtn.wMsg = SUNPOSErrorCode.ERR_RESPONSE_ERROR.ToString();
                                    break;
                                case "REQUEST_CHECKING":
                                    _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_REQUEST_CHECKING;
                                    _rtn.wMsg = SUNPOSErrorCode.ERR_REQUEST_CHECKING.ToString();
                                    break;
                                case "RESPONSE_FAIL":
                                    _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_NOENOUGH_POINT;
                                    _rtn.wMsg = SUNPOSErrorCode.ERR_NOENOUGH_POINT.ToString();
                                    break;
                            }

                            if (result.wQueryStr != null) {
                                var _data = (JObject)JsonConvert.DeserializeObject(result.wQueryStr);
                                if (_data != null) {
                                    JToken _detail = _data.SelectToken("BTM_SubmitExpense_Data");
                                    if (_detail != null) {
                                        _rtn.wDetail = _detail.ToObject<SUNPOS_CheckExpenseDetail[]>();
                                    }
                                }
                            }
                        } else {
                            _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_REQUESTID_NOT_FOUND;
                            _rtn.wMsg = SUNPOSErrorCode.ERR_REQUESTID_NOT_FOUND.ToString();
                        }
                    }

                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("SUNPOS_CheckExpense", _ex);
                    _rtn.ThrowException(_ex);
                }
            }

            return Json(_rtn);
        }

        /// <summary>
        /// 12.13 SUNPOS_CheckAgentPoint  
        /// OP#39743,SUNPOS API,參考 CheckAgentPoint 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [HttpPost]
        public JsonResult<SUNPOS_CheckAgentPointRp> SUNPOS_CheckAgentPoint([FromBody] SUNPOS_CheckAgentPointRt pRt) {

            SUNPOS_CheckAgentPointRp _rtn = new SUNPOS_CheckAgentPointRp();

            if (pRt == null || !ModelState.IsValid || string.IsNullOrEmpty(pRt.wAgentCodeIn)) {
                _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _rtn.wMsg = SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    string _yearMth = DateTime.Now.ToString("yyyyMM");
                    int? _code = 0;
                    string _msg = "";
                    decimal _pFxRate_HKD = 1;
                    decimal _pFxRate_CNY = 1;
                    decimal _pFxRate_PHP = 1;
                    decimal _pFxRate_AUD = 1;
                    decimal _pFxRate_KRW = 1;
                    decimal _pFxRate_USD = 1;

                    using (ApiSCDataContext _dc = new ApiSCDataContext(__cs_API)) {
                        List<GetMthEndCurrListResult> _currList = new List<GetMthEndCurrListResult>();
                        _currList = _dc.GetMthEndCurrList(_yearMth).ToList();
                        if (_currList != null) {
                            _pFxRate_HKD = _currList.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            _pFxRate_CNY = _currList.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            _pFxRate_PHP = _currList.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            _pFxRate_AUD = _currList.Where(x => x.wCurrCode == "AUD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            _pFxRate_KRW = _currList.Where(x => x.wCurrCode == "KRW" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            _pFxRate_USD = _currList.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                        }

                        List<GetAgentPointExp_V2Result> _AgentPointExp_V2Result = new List<GetAgentPointExp_V2Result>();
                        _AgentPointExp_V2Result = _dc.GetAgentPointExp_V2(_yearMth, pRt.wAgentCodeIn, "", ref _code, ref _msg).ToList();

                        if (_AgentPointExp_V2Result != null) {
                            _rtn.wOutstandingPoints =
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((_pFxRate_HKD == 0) ? 1 : _pFxRate_HKD) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((_pFxRate_CNY == 0) ? 1 : _pFxRate_CNY) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((_pFxRate_PHP == 0) ? 1 : _pFxRate_PHP) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((_pFxRate_AUD == 0) ? 1 : _pFxRate_AUD) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((_pFxRate_KRW == 0) ? 1 : _pFxRate_KRW) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((_pFxRate_USD == 0) ? 1 : _pFxRate_USD);

                            decimal _totalNonSharePoint =
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((_pFxRate_HKD == 0) ? 1 : _pFxRate_HKD) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((_pFxRate_CNY == 0) ? 1 : _pFxRate_CNY) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((_pFxRate_PHP == 0) ? 1 : _pFxRate_PHP) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((_pFxRate_AUD == 0) ? 1 : _pFxRate_AUD) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((_pFxRate_KRW == 0) ? 1 : _pFxRate_KRW) +
                            _AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((_pFxRate_USD == 0) ? 1 : _pFxRate_USD);

                            //OP#23539,消費計算機的問題，如果永利分Column的總數為負數，才需要加到餘額，否則不需要加
                            if (_totalNonSharePoint < 0) {
                                _rtn.wOutstandingPoints = _rtn.wOutstandingPoints + _totalNonSharePoint;
                            }

                            //OP#23539,消費計算機的問題,積分餘額為負數的時候，不需要改變積分餘額的數，改的是購物餘額，詳情看OP#18807
                            //if (_rtn.wOutstandingPoints < 0)
                            //    _rtn.wOutstandingPoints *= 0.8m;   //2018-08-29 OP#18807,當有剔卡外消費且積分餘額為負數時，需 *0.8

                            if (_rtn.wOutstandingPoints >= 0) {
                                _rtn.wOutstandingShoping = _rtn.wOutstandingPoints * 0.8m;   //2018-08-29 OP#18807,當積分餘額為正數時，需 *0.8
                            } else {
                                _rtn.wOutstandingShoping = _rtn.wOutstandingPoints;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("SUNPOS_CheckAgentPoint", _ex);
                    _rtn.ThrowException(_ex);
                }
            }

            return Json(_rtn);
        }
    }
}
