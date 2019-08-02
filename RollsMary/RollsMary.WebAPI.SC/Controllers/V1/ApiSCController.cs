using AcsFabric.Data.Helper;
using Newtonsoft.Json;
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
using RollsMary.WebAPI.SC.Service;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.Cors;
using System.Web.Http.Results;
using System.Xml.Linq;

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
                                                   + "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAxigiCktM5CJBZnfoVqNr"
                                                   + "lsGlcd0NYNe7zU/Tyo7HRF4WTYeLYxxdy+/Kv4Tv9oOxyOr2JRPvex66BHQaE9jf"
                                                   + "VxZTDXdQ5/pyZZmdVxJK6fVRwJj8a0W6VHp3xoRHHPcNdb7dZ9X+y3Nb1Y86Mh9n"
                                                   + "XdFi7GjJ6kI6/kShub2AwiLWDjMh3s78ZjmG0qAf4FHW6oDle9jatczkmrRXEPm2"
                                                   + "gPOCThT4Woni7SqMxNYZp9UvLvEs2nDPmPeaurvXNaWm6cwoZXSE6dCRrUZdD/xH"
                                                   + "LmHg7vwe+E7I8rTgHzFtLwQ02Hs4yf0AN8BlkWVIBgzuc/8x9gO9nXLXctc08WeY"
                                                   + "1QIDAQAB"
                                                   + "-----END PUBLIC KEY-----";
        private const string __publickey_PIT = "BgIAAACkAABSU0ExAAQAAAEAAQBRH43oQATwVEfTpOCMq2Rs8YKVFat0dX9B5US7UZhEjjp5agDS6a5vNsfqlifF8FneEbcYyEIvdxyoF5OQS1IgWb+KGAHn3lT4/aHSK0BkiRSU5hPdvWcXscIXzJh74GdROkKh7HsOnL35dwxG4G1mVCsudXPHj5yia0gWA9ozxw==";
        private const string __privatekey_PIT = "BwIAAACkAABSU0EyAAQAAAEAAQBRH43oQATwVEfTpOCMq2Rs8YKVFat0dX9B5US7UZhEjjp5agDS6a5vNsfqlifF8FneEbcYyEIvdxyoF5OQS1IgWb+KGAHn3lT4/aHSK0BkiRSU5hPdvWcXscIXzJh74GdROkKh7HsOnL35dwxG4G1mVCsudXPHj5yia0gWA9ozx2Nt0CFekGOJhOboumOh2O29irpU9cK36LlYifiU1rxMXFJ1BU5+4fPQcK+PPuf927rkU2M8XbbwC2bsmPQpFf67aL8kChZYqqbismVuv2gmAy4yOeiLam6tvPghffvlj/AkKUxPSeKScKEOO1rIe615hevyoDw50DancpWjq7TINdfREh/AygR9pkWUjLC8goXGfwIxrquYw9vzr4OAUVQ4w5W9IPuT5L2dl+IuWBu3S9CJfDKq5uYZrIYp8BYCX2m9bkQN8tAmpqpBNsQSUCMHcBJRMKE6e0go3L750iw4jvU+84qYEKfzmU1fCp7tpu8V+qMnnxlI7q9fRkubcla6ENU40iz4hpWasZTL5hGBP2N3DzyDeB68vhuRIlYcS3Lz4DNYRQpdh89B15gRM7wEktaq1frmyorLwsqJAHBKEavgSIGZvj1m4EJ2q237GFJu8mTzGXmGywCaphT5MPBH2zjbvhGi8YTx0kmGB4blqkL+iKkspDkEDRKhEupSkmiDNQCLL9ZVcMgRoonxXuW6VvSVN2g33FyQvanSPQRMZNKbRb6wdEHA4Ip1jOjJwu1dVwEGhlFj8DsRx4FCt6E=";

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
                    } else if (new string[] { "BTM" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
                        string[] tokenParams;
                        string token = _rp.BTM_SubmitExpense_Data[0].token;
                        tokenParams = Func.DecryptAgentQRCode(token);

                        if (Convert.ToDateTime(tokenParams[3]).AddMinutes(5) < DateTime.UtcNow.AddHours(8)) {
                            _rtn.wMsgNo = 20000007;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "The QR code is expired.";
                            _isValid = false;
                        }

                    } else if (!(_rp.sys_source == "TG" && (_rp.sys_function == "SETEXPTRANSFER" || _rp.sys_function == "SETEXPTRANSFER_V2"))
                        && !(_rp.sys_source == "SUN" && new string[] { "SETTRANSFERCENTRE", "SETIVR", "SETCREDIT", "SET_NOTIFY_DATE", "SET_DNAGENT_PROFILE", "SET_OVERDUE_APPROVAL", "SET_DNAGENT_DEFAULT_SET", "SET_AGENT_CALL_PERIOD", "SET_AGENT_CUST_CREDIT", "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH", "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION", "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE", "SET_AG_BPLAYRATIO", "SET_AG_BPLAYRATIO_COMP", "SET_AG_SELF_CONDITIONSET", "SET_AG_DOWN_CONDITIONSET", "SET_AG_HOLD_CHIP_TRAN", "SET_AG_CANCEL_HOLD_CHIP_TRAN", "SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET" }.Contains(_rp.sys_function))
                        && !(_rp.sys_source == "SUNTRIP" && new string[] { "SYNC_EXPENSE", "SYNC_EXPENSE_V2", "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH" }.Contains(_rp.sys_function))
                        && !(_rp.sys_source == "PITPAD" && _rp.sys_function == "IVR_PARTIAL")
                        && !(_rp.sys_source == "BTM" && _rp.sys_function == "QR_EXPENSE")
                        ) {
                        _rtn.wMsgNo = 20000004;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Parameter: sys_source and sys_function not match";
                        _isValid = false;
                    } else if (_rp.sys_source != "PITPAD"
                        && !(_rp.sys_source == "SUN" && new string[] { "SETCREDIT", "SET_NOTIFY_DATE", "SET_DNAGENT_PROFILE", "SET_OVERDUE_APPROVAL", "SET_DNAGENT_DEFAULT_SET", "SET_AGENT_CALL_PERIOD", "SET_AGENT_CUST_CREDIT", "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH", "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION", "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE", "SET_AG_BPLAYRATIO", "SET_AG_BPLAYRATIO_COMP", "SET_AG_SELF_CONDITIONSET", "SET_AG_DOWN_CONDITIONSET", "SET_AG_HOLD_CHIP_TRAN", "SET_AG_CANCEL_HOLD_CHIP_TRAN", "SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET" }.Contains(_rp.sys_function))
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
                        if (string.IsNullOrEmpty(_saad.pAuthIdentity)) {
                            _rtn.wMsgNo = 999;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "AuthIdentity cannot be null.";
                            _isValid = false;
                        } else if (_saad.Lst == null) {
                            _rtn.wMsgNo = 999;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "AgentAuthAceessRight List cannot be null.";
                            _isValid = false;
                        } else if (_saad.pSex == '\0') {
                            _rtn.wMsgNo = 999;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Sex cannot be null.";
                            _isValid = false;
                        }
                    }
                }

                if (_isValid) {

                    SC_GetAgentIVRResult _ivr = _webApiInfo.SC_GetAgentIVR(string.IsNullOrEmpty(_rp.agentcodein_auth) ? _rp.agentcodein : _rp.agentcodein_auth);


                    //Add verify_digits
                    if ((_rp.sys_source == "SUN" && new string[] { "SETTRANSFERCENTRE", "SETCREDIT", "SET_NOTIFY_DATE", "SET_DNAGENT_PROFILE", "SET_OVERDUE_APPROVAL", "SET_DNAGENT_DEFAULT_SET", "SET_AGENT_CALL_PERIOD", "SET_AGENT_CUST_CREDIT", "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH", "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION", "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE", "SET_AG_BPLAYRATIO", "SET_AG_BPLAYRATIO_COMP", "SET_AG_SELF_CONDITIONSET", "SET_AG_DOWN_CONDITIONSET", "SET_AG_HOLD_CHIP_TRAN", "SET_AG_CANCEL_HOLD_CHIP_TRAN", "SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET" }.Contains(_rp.sys_function)) ||
                            (_rp.sys_source == "SUNTRIP" && new string[] { "SETAUTH", "SET_AUTH_ACCESS", "SET_AGENT_AUTH" }.Contains(_rp.sys_function)) ||
                            (_rp.sys_source == "BTM" && new string[] { "QR_EXPENSE" }.Contains(_rp.sys_function))) {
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
                    if (new string[] { "BTM" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {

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
                         "SET_AG_OVERDUE_MARKER_SET", "SET_AG_CONDITION_SET", "SET_AG_COMMSET", "SET_AG_COMMSET_LOCATION", "SET_AG_COMMSET_COMP", "SET_AG_COMMSET_CURRCODE","SET_AG_BPLAYRATIO","SET_AG_BPLAYRATIO_COMP","SET_AG_SELF_CONDITIONSET","SET_AG_DOWN_CONDITIONSET","SET_AG_HOLD_CHIP_TRAN","SET_AG_CANCEL_HOLD_CHIP_TRAN", "SET_AG_ENABLE_APPS_SETTING", "SET_AG_CREDIT_SET"}.Contains(_rp.sys_function))
                        && !(_rp.sys_source == "SUNTRIP" && new string[] { "SYNC_EXPENSE_V2" }.Contains(_rp.sys_function))
                        && !(_rp.sys_source == "PITPAD" && _rp.sys_function == "IVR_PARTIAL")
                        && !(_rp.sys_source == "BTM" && _rp.sys_function == "QR_EXPENSE")
                        ) {
                            _smsInfo.SetTransferSMS(_smsRt, ref _smsResultMsg);
                            //if (_rp.dial_code == "86")
                            //    _smsInfo.SetOneTimePassword("86", "13926992852",/*_rp.dial_code, _rp.tel,*/ _rp.agentcodein, _resultLst.FirstOrDefault().wOneTimePassword, _resultLst.FirstOrDefault().wRequestID);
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

                        if (new string[] { "BTM" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
                            ////call SUN api 

                            string pToken = _rp.BTM_SubmitExpense_Data[0].token;
                            string[] tokenParams;
                            tokenParams = Func.DecryptAgentQRCode(pToken);
                            string pDeviceId = tokenParams[5];


                            string _RequestAppsExpense_url = _webApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "SUN_WALLET_URL" }, ref __errMsg).Select(s => s.wValue).FirstOrDefault();
                            _RequestAppsExpense_url = _RequestAppsExpense_url + "/btmPosQrSCan/requestExpense";

                            Dictionary<string, string> _dict = new Dictionary<string, string>();

                            _dict.Add("requestID", _rec.wRequestID.ToString());
                            _dict.Add("device_id", pDeviceId);
                            _dict.Add("token", pToken);

                            string _res = Utils.PostDataToRESTSimple(_RequestAppsExpense_url, Utils.CreateFormattedPostRequest2(_dict), "JSON2");
                            string _postData = Utils.CreateFormattedPostRequest(_dict);

                            _webApiInfo.SetPostrUrlLog("BTM_QRCODE_REQUEST", _RequestAppsExpense_url, _postData, _res, _rec.wRequestID);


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

                        } else if (string.IsNullOrEmpty(_rp.wOneTimePassword) && new string[] { "TG", "SUN", "SUNTRIP", "BTM" }.Contains(_systemCode)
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
                        }


                        if (new string[] { "BTM" }.Contains(_rp.sys_source) && _rp.sys_function == "QR_EXPENSE") {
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
                        case "BTM":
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
                                                UsrSMSGroupSet.Add(new GetUsrSMSGroupSetModel() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A', RecordState = "I" });
                                                UsrSMSGroupSet.Add(new GetUsrSMSGroupSetModel() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A', RecordState = "I" });
                                            }

                                            //Generate CountryCode List
                                            List<GetCountryCodeResult> _getCountryCode = _webApiInfo.GetCountryCode().ToList();

                                            //Generate GetUsrSMSTel_ByUserResult
                                            List<GetUsrSMSTel_ByUserModel> _usrSMSTelChangeList = new List<GetUsrSMSTel_ByUserModel>();
                                            GetUsrSMSTel_ByUserModel _usrSMSTelChangeListItem = new GetUsrSMSTel_ByUserModel();

                                            if (!string.IsNullOrWhiteSpace(_saad.pAuthIdentity) && !string.IsNullOrWhiteSpace(_saad.pAuthIdentity)) {
                                                _usrSMSTelChangeListItem.RowID = 0;
                                                _usrSMSTelChangeListItem.wAgentCodeIn = ".";
                                                _usrSMSTelChangeListItem.wSMSGrp = "TEL_GRP_TEL";
                                                _usrSMSTelChangeListItem.wType = "AUTH";
                                                _usrSMSTelChangeListItem.RecordState = "I";

                                                for (int i = 0; i < _byTel.Length; i++) {
                                                    _usrSMSTelChangeListItem = new GetUsrSMSTel_ByUserModel() {
                                                        RowID = 0,
                                                        wAgentCodeIn = "",
                                                        wSMSGrp = "TEL_GRP_TEL",
                                                        wType = "AUTH",
                                                        RecordState = "I",
                                                        wDialCode = _byTelCode[i],
                                                        wTel = _byTel[i],
                                                        wCountryCode = _getCountryCode.First(item => item.wDialCode == Int32.Parse(_byTelCode[i])).wCountryCode

                                                    };
                                                    _usrSMSTelChangeList.Add(_usrSMSTelChangeListItem);
                                                }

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
                                                wSex = _saad.pSex,
                                                wLang1 = _saad.pLang,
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
                                                wAuthIdentity = _saad.pAuthIdentity,
                                                wAgentType = _saad.pAgentType,
                                                wIDType = _saad.pIdCardType,
                                                wIDNo = _saad.pIdCardNo,
                                                wUpdBy = 1000000000,
                                                wSync_IMMEDIATE = "Y",
                                                wPassptExpiry = _saad.pIdExpireDate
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
                                switch (_requestData.sys_function) {
                                    case "SYNC_EXPENSE":
                                    case "SYNC_EXPENSE_V2":
                                        #region SYNC_EXPENSE
                                        List<SyncExpenseRt> _rtLst = new List<SyncExpenseRt>();
                                        List<string> _rtnExpenseRid = new List<string>();
                                        SyncExpenseRtn _syncExpRtn = new SyncExpenseRtn();
                                        _rtn.wSuccess = false;
                                        _rtLst = (from q in _requestData.SunTrip_SyncExpense_Data
                                                  select new SyncExpenseRt() {
                                                      acsRowId = q.acsRowId,
                                                      dataSource = q.dataSource,
                                                      compNo = q.compNo,
                                                      agentCodeIn = q.agentCodeIn,
                                                      customerName = q.customerName,
                                                      debitDate = q.debitDate,
                                                      expenseDatetime = q.expenseDatetime,
                                                      type = (EXP_TYPE)Enum.Parse(typeof(EXP_TYPE), q.type, true),
                                                      unit = q.unit,
                                                      unitPrice = q.unitPrice,
                                                      voucherNo = q.voucherNo,
                                                      referenceNo = q.referenceNo,
                                                      debitAmount = q.debitAmount,
                                                      expenseAmount = q.expenseAmount,
                                                      remark = q.remark,
                                                      expCategory = (EXP_CATEGORY)Enum.Parse(typeof(EXP_CATEGORY), q.expCategory, true),
                                                      operation = OPERATION.INSERT,
                                                      acsRefundRid = 0
                                                  }).ToList();

                                        foreach (SyncExpenseRt _rt in _rtLst) {
                                            _syncExpRtn = SyncExpense(_rt);
                                            _rtn.wMsgNo = _syncExpRtn.wMsgNo;
                                            _rtn.wMsg = _syncExpRtn.wMsg;
                                            _rtn.wSuccess = _rtn.wSuccess || (_syncExpRtn.wMsgNo == 0);
                                            if (_syncExpRtn.wSuccess) {
                                                _rtnExpenseRid.Add(_rtn.wRtnStr);
                                            } else {
                                                return _rtn;
                                            }
                                        }
                                        _rtn.wRtnStr = _rtnExpenseRid.Aggregate((i, j) => i + "," + j);

                                        if (_rtnExpenseRid.Count > 0) {
                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'Y', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                        }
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
                                                UsrSMSGroupSet.Add(new GetUsrSMSGroupSetModel() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A', RecordState = "I" });
                                                UsrSMSGroupSet.Add(new GetUsrSMSGroupSetModel() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A', RecordState = "I" });
                                            }

                                            //Generate CountryCode List
                                            List<GetCountryCodeResult> _getCountryCode = _webApiInfo.GetCountryCode().ToList();

                                            //Generate GetUsrSMSTel_ByUserResult
                                            List<GetUsrSMSTel_ByUserModel> _usrSMSTelChangeList = new List<GetUsrSMSTel_ByUserModel>();
                                            GetUsrSMSTel_ByUserModel _usrSMSTelChangeListItem = new GetUsrSMSTel_ByUserModel();

                                            if (!string.IsNullOrWhiteSpace(_saad.pAuthIdentity) && !string.IsNullOrWhiteSpace(_saad.pAuthIdentity)) {
                                                _usrSMSTelChangeListItem.RowID = 0;
                                                _usrSMSTelChangeListItem.wAgentCodeIn = ".";
                                                _usrSMSTelChangeListItem.wSMSGrp = "TEL_GRP_TEL";
                                                _usrSMSTelChangeListItem.wType = "AUTH";
                                                _usrSMSTelChangeListItem.RecordState = "I";

                                                for (int i = 0; i < _byTel.Length; i++) {
                                                    _usrSMSTelChangeListItem = new GetUsrSMSTel_ByUserModel() {
                                                        RowID = 0,
                                                        wAgentCodeIn = "",
                                                        wSMSGrp = "TEL_GRP_TEL",
                                                        wType = "AUTH",
                                                        RecordState = "I",
                                                        wDialCode = _byTelCode[i],
                                                        wTel = _byTel[i],
                                                        wCountryCode = _getCountryCode.First(item => item.wDialCode == Int32.Parse(_byTelCode[i])).wCountryCode

                                                    };
                                                    _usrSMSTelChangeList.Add(_usrSMSTelChangeListItem);
                                                }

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
                                                wSex = _saad.pSex,
                                                wLang1 = _saad.pLang,
                                                wLang2 = "EN",
                                                wCageCodeIn = "9500000001",
                                                wGroupNo = UpLvAgent.wGroupNo,
                                                wAgentNo = "",
                                                wAgentCodeIn = ".",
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
                                                wAuthIdentity = _saad.pAuthIdentity,
                                                wAgentType = _saad.pAgentType,
                                                wIDType = _saad.pIdCardType,
                                                wIDNo = _saad.pIdCardNo,
                                                wUpdBy = 1000000000,
                                                wPassptExpiry = _saad.pIdExpireDate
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
                                            //2019-3-28 一熊戶口同步的問題
                                            //_agentDtlResult.wFromPage = "SC_SET_AGENT_AUTH";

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

                                            ////call 原來的API 不寫入隊列 這裡不確認sp返回的類型 
                                            //_webApiInfo.SynRecToOthLineGrp(_agentDtlResult.wCompNo, _agentDtlResult.RowID, "I", _agentDtlResult.wLineGrp, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                            ////call 不成功
                                            //if (_apiDone_ErrMsg != "OK") {
                                            //    _webApiInfo.SynRecToOtherParties(_agentDtlResult.RowID, _pXMLString, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                            //}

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
                                            //_saad.pIdCardPhoto = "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";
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

                                                string _pXMLStrPhoto = Transform.ToXML<GetDocumentResult>(rt.pDocumentModel).InnerXml;
                                                if (_fileExt.Contains(rt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && rt.bActionType == 'I' && rt.pDocumentModel.All(m => m.wSizeType == 'O' || m.wSizeType == null)) {
                                                    _webApiInfo.SetDocumentWithThumbnail(_pXMLStrPhoto, rt.pByteFile, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                                } else {
                                                    _webApiInfo.SetDocument(_pXMLStrPhoto, rt.pByteFile, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                }
                                            }

                                            //Sync Agent "SUNAppAgent"
                                            if (!string.IsNullOrWhiteSpace(_newAgentCodeIn)) {
                                                List<GetApiLogQueue_ReferRIDResult> _apilogData = _webApiInfo.GetApiLogQueue_ReferRID("SUNAppAgent", long.Parse(_newAgentCodeIn));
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
                            case "BTM":
                                switch (_requestData.sys_function) {
                                    case "QR_EXPENSE":
                                        #region QR_EXPENSE
                                        int? _rtnErrCd = 0;
                                        string _rtnMsg = string.Empty;
                                        var requestSubData = _requestData.BTM_SubmitExpense_Data.FirstOrDefault();
                                        try {
                                            BTMSubmitExpenseRt _rt = new BTMSubmitExpenseRt() {
                                                wAgentCodeIn = _requestData.agentcodein,
                                                wRequestAgentCodeIn = requestSubData.agent_codein,
                                                wType = (EXP_TYPE)Enum.Parse(typeof(EXP_TYPE), requestSubData.tx_type, true),
                                                wCurrCode = requestSubData.currency,
                                                wExpenseAmount = requestSubData.amount,
                                                wRemark = requestSubData.exp_remarks,
                                                wExpLocation = requestSubData.pos_position,
                                                wCardCodeIn = requestSubData.btm_card_no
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

                                        } catch (Exception _ex) {
                                            _rtn.wStatus = "BTM SetExpTransfer Failed";
                                            _rtn.wStatusMsg = "All Password OK But SetExpTransfer Failed";
                                            _rtn.wMsgNo = _rtnErrCd ?? 999;
                                            _rtn.wSuccess = false;
                                            _rtn.wMsg += _ex.Message;
                                            _isValid = false;
                                            _webApiInfo.SetApiAuthDone(_rp.wRequestID, "", 'N', _rtn.wMsg + "  " + pData, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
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
                                _smsInfo.SetTransferSMS(_smsRt, ref _smsResultMsg);
                                //if (_rp.dial_code == "86")
                                //    _smsInfo.SetOneTimePassword("86", "13926992852",/*_rp.dial_code, _rp.tel,*/ _rp.agentcodein, _resultLst.FirstOrDefault().wOneTimePassword, _resultLst.FirstOrDefault().wRequestID);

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
                        _dc.SC_SetExpTran(pRt.acsRowId, pRt.referenceNo, pRt.voucherNo, pRt.compNo, pRt.agentCodeIn, pRt.customerName, pRt.debitDate, pRt.expenseDatetime, pRt.type.ToString(), pRt.unit, pRt.unitPrice, pRt.debitAmount, pRt.expenseAmount, pRt.remark, pRt.expCategory.ToString(), pRt.dataSource, pRt.operation.ToString(), pRt.acsRefundRid, ref _rtnRowId, ref _rtnErrCd, ref _rtnMsg);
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
    }
}
