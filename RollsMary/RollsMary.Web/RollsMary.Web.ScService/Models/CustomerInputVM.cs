using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace SCService.Models
{
    public class CustomerInputVM
    {
        public CustomerInputM CustomerInputM { get; set;}
        public string requestId {get; set;}
        public string lang_code { get;set;}
        public string sys_source { get; set; }
        public string verify_digits { get; set; }
        public string scRemark { get; set; }
        public string failURL { get; set; }
        public string successURL { get; set; }
        public int RemainTime { get; set; }

        public string ivrPassword1 { get; set; }
        public string ivrPassword2 { get; set; }
        public string ivrPassword3 { get; set; }
        public string ivrPassword4 { get; set; }
        public string wOneTimePassword { get; set; }

        public string msgCode() {

            string msgCode = "";

            if (!string.IsNullOrEmpty(requestId)) {

                try
                {
                    msgCode = requestId.Substring(6, requestId.Length - 6);
                }
                catch(Exception e) {

                }

            }

            return msgCode;
        }

        public string getConfirm() //確定
        {
            switch (lang_code)
            {
                case Lookup.t_lang:
                    return Lookup.t_confirm;
                case Lookup.c_lang:
                    return Lookup.c_confirm;
                case Lookup.e_lang:
                    return Lookup.e_confirm;
                case Lookup.j_lang:
                    return Lookup.j_confirm;
                case Lookup.k_lang:
                    return Lookup.k_confirm;
                case Lookup.h_lang:
                    return Lookup.h_confirm;
                default:
                    return Lookup.t_confirm;
            }
        }

        public string getmsg()
        {
            switch (lang_code)
            {
                case Lookup.t_lang:
                    return Lookup.t_msg;
                case Lookup.c_lang:
                    return Lookup.c_msg;
                case Lookup.e_lang:
                    return Lookup.e_msg;
                case Lookup.j_lang:
                    return Lookup.j_msg;
                case Lookup.k_lang:
                    return Lookup.k_msg;
                case Lookup.h_lang:
                    return Lookup.h_msg;
                default:
                    return Lookup.t_msg;
            }
        }

        public string getAlertTitle() //轉賬失敗
        {
            switch (lang_code)
            {
                case Lookup.t_lang:
                    return Lookup.t_av_title;
                case Lookup.c_lang:
                    return Lookup.c_av_title;
                case Lookup.e_lang:
                    return Lookup.e_av_title;
                case Lookup.j_lang:
                    return Lookup.j_av_title;
                case Lookup.k_lang:
                    return Lookup.k_av_title;
                case Lookup.h_lang:
                    return Lookup.h_av_title;
                default:
                    return Lookup.t_av_title;
            }
        }

        public string getAlertTitle1() //提示
        {
            switch (lang_code)
            {
                case Lookup.t_lang:
                    return Lookup.t_av_title1;
                case Lookup.c_lang:
                    return Lookup.c_av_title1;
                case Lookup.e_lang:
                    return Lookup.e_av_title1;
                case Lookup.j_lang:
                    return Lookup.j_av_title1;
                case Lookup.k_lang:
                    return Lookup.k_av_title1;
                case Lookup.h_lang:
                    return Lookup.h_av_title1;
                default:
                    return Lookup.t_av_title1;
            }
        }

        public string getsubtitle()
        {
            switch (lang_code)
            {
                case Lookup.t_lang:
                    return Lookup.t_subtitle;
                case Lookup.c_lang:
                    return Lookup.c_subtitle;
                case Lookup.e_lang:
                    return Lookup.e_subtitle;
                case Lookup.j_lang:
                    return Lookup.j_subtitle;
                case Lookup.k_lang:
                    return Lookup.k_subtitle;
                case Lookup.h_lang:
                    return Lookup.h_subtitle;
                default:
                    return Lookup.t_subtitle;
            }
        }
        public string getsubtitle1()
        {
            switch (lang_code)
            {
                case Lookup.t_lang://繁
                    return Lookup.t_subtitle1;
                case Lookup.c_lang://簡
                    return Lookup.c_subtitle1;
                case Lookup.e_lang://英
                    return Lookup.e_subtitle1;
                case Lookup.j_lang://日
                    return Lookup.j_subtitle1;
                case Lookup.k_lang://韓
                    return Lookup.k_subtitle1;
                case Lookup.h_lang://泰
                    return Lookup.h_subtitle1;
                default:
                    return Lookup.t_subtitle1;
            }
        }

        public string getDigit(int number)
        {
            if (!string.IsNullOrEmpty(verify_digits))
            {            
                if (verify_digits.Contains('-'))
                {
                    string[] digitsList = verify_digits.Split('-');

                    if(digitsList.Count() < 4)
                    {
                        return "";
                    }
                    else
                    {                     
                        switch (lang_code)
                        {
                            case Lookup.t_lang:
                                return "第" + digitsList[number] + "個位:";
                            case Lookup.c_lang:
                                return "第" + digitsList[number] + "个位:";
                            case Lookup.e_lang:

                                if (digitsList[number] == "1")
                                {
                                    return digitsList[number] + "st digit:";
                                }
                                else if (digitsList[number] == "2")
                                {
                                    return digitsList[number] + "nd digit:";
                                }
                                else if (digitsList[number] == "3")
                                {
                                    return digitsList[number] + "rd digit:";
                                }
                                else
                                {
                                    return digitsList[number] + "th digit:";
                                }

                            case Lookup.j_lang:

                                return digitsList[number] + "ケタ目:";

                            case Lookup.k_lang:

                                return digitsList[number] + "번째 자리:";

                            case Lookup.h_lang:

                                return "หลักที่ " + digitsList[number] + ":";
                     
                            default:
                                return "第" + digitsList[number] + "個位:";
                        }
                    }
                }
                return "";
            }
            else
            {
                return "";
            }
        }

        public string getMsg(string errorCode)
        {
            if (errorCode == "10000026")
            {               
                switch (lang_code)
                {
                    case Lookup.t_lang://繁
                        return Lookup.t_10000026;
                    case Lookup.c_lang://簡
                        return Lookup.c_10000026;
                    case Lookup.e_lang://英
                        return Lookup.e_10000026;
                    case Lookup.j_lang://日
                        return Lookup.j_10000026;
                    case Lookup.k_lang://韓
                        return Lookup.k_10000026;
                    case Lookup.h_lang://泰
                        return Lookup.h_10000026;
                    default:
                        return Lookup.t_10000026;
                }
            }
            else if (errorCode == "10000027")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10000027;
                    case Lookup.c_lang:
                        return Lookup.c_10000027;
                    case Lookup.e_lang:
                        return Lookup.e_10000027;
                    case Lookup.j_lang:
                        return Lookup.j_10000027;
                    case Lookup.k_lang:
                        return Lookup.k_10000027;
                    case Lookup.h_lang:
                        return Lookup.h_10000027;
                    default:
                        return Lookup.t_10000027;
                }
            }
            else if (errorCode == "10005002")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10005002;
                    case Lookup.c_lang:
                        return Lookup.c_10005002;
                    case Lookup.e_lang:
                        return Lookup.e_10005002;
                    case Lookup.j_lang:
                        return Lookup.j_10005002;
                    case Lookup.k_lang:
                        return Lookup.k_10005002;
                    case Lookup.h_lang:
                        return Lookup.h_10005002;
                    default:
                        return Lookup.t_10005002;
                }
            }
            else if (errorCode == "10005003")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10005003;
                    case Lookup.c_lang:
                        return Lookup.c_10005003;
                    case Lookup.e_lang:
                        return Lookup.e_10005003;
                    case Lookup.j_lang:
                        return Lookup.j_10005003;
                    case Lookup.k_lang:
                        return Lookup.k_10005003;
                    case Lookup.h_lang:
                        return Lookup.h_10005003;
                    default:
                        return Lookup.t_10005003;
                }
            }
            else if (errorCode == "20000010")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_20000010;
                    case Lookup.c_lang:
                        return Lookup.c_20000010;
                    case Lookup.e_lang:
                        return Lookup.e_20000010;
                    case Lookup.j_lang:
                        return Lookup.j_20000010;
                    case Lookup.k_lang:
                        return Lookup.k_20000010;
                    case Lookup.h_lang:
                        return Lookup.h_20000010;
                    default:
                        return Lookup.t_20000010;
                }
            }
            else if (errorCode == "20000014")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_20000014;
                    case Lookup.c_lang:
                        return Lookup.c_20000014;
                    case Lookup.e_lang:
                        return Lookup.e_20000014;
                    case Lookup.j_lang:
                        return Lookup.j_20000014;
                    case Lookup.k_lang:
                        return Lookup.k_20000014;
                    case Lookup.h_lang:
                        return Lookup.h_20000014;
                    default:
                        return Lookup.t_20000014;
                }
            }
            else if (errorCode == "20000015")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_20000015;
                    case Lookup.c_lang:
                        return Lookup.c_20000015;
                    case Lookup.e_lang:
                        return Lookup.e_20000015;
                    case Lookup.j_lang:
                        return Lookup.j_20000015;
                    case Lookup.k_lang:
                        return Lookup.k_20000015;
                    case Lookup.h_lang:
                        return Lookup.h_20000015;
                    default:
                        return Lookup.t_20000015;
                }
            }
            else if (errorCode == "20000016")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_20000016;
                    case Lookup.c_lang:
                        return Lookup.c_20000016;
                    case Lookup.e_lang:
                        return Lookup.e_20000016;
                    case Lookup.j_lang:
                        return Lookup.j_20000016;
                    case Lookup.k_lang:
                        return Lookup.k_20000016;
                    case Lookup.h_lang:
                        return Lookup.h_20000016;
                    default:
                        return Lookup.t_20000016;
                }
            }
            else if (errorCode == "10016005")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10016005;
                    case Lookup.c_lang:
                        return Lookup.c_10016005;
                    case Lookup.e_lang:
                        return Lookup.e_10016005;
                    case Lookup.j_lang:
                        return Lookup.j_10016005;
                    case Lookup.k_lang:
                        return Lookup.k_10016005;
                    case Lookup.h_lang:
                        return Lookup.h_10016005;
                    default:
                        return Lookup.t_10016005;
                }
            }
            else if (errorCode == "10016006")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10016006;
                    case Lookup.c_lang:
                        return Lookup.c_10016006;
                    case Lookup.e_lang:
                        return Lookup.e_10016006;
                    case Lookup.j_lang:
                        return Lookup.j_10016006;
                    case Lookup.k_lang:
                        return Lookup.k_10016006;
                    case Lookup.h_lang:
                        return Lookup.h_10016006;
                    default:
                        return Lookup.t_10016006;
                }
            }
            else if (errorCode == "10016007")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10016007;
                    case Lookup.c_lang:
                        return Lookup.c_10016007;
                    case Lookup.e_lang:
                        return Lookup.e_10016007;
                    case Lookup.j_lang:
                        return Lookup.j_10016007;
                    case Lookup.k_lang:
                        return Lookup.k_10016007;
                    case Lookup.h_lang:
                        return Lookup.h_10016007;
                    default:
                        return Lookup.t_10016007;
                }
            }
            else if (errorCode == "10016010")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10016010;
                    case Lookup.c_lang:
                        return Lookup.c_10016010;
                    case Lookup.e_lang:
                        return Lookup.e_10016010;
                    case Lookup.j_lang:
                        return Lookup.j_10016010;
                    case Lookup.k_lang:
                        return Lookup.k_10016010;
                    case Lookup.h_lang:
                        return Lookup.h_10016010;
                    default:
                        return Lookup.t_10016010;
                }
            }
            else if (errorCode == "10016011")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10016011;
                    case Lookup.c_lang:
                        return Lookup.c_10016011;
                    case Lookup.e_lang:
                        return Lookup.e_10016011;
                    case Lookup.j_lang:
                        return Lookup.j_10016011;
                    case Lookup.k_lang:
                        return Lookup.k_10016011;
                    case Lookup.h_lang:
                        return Lookup.h_10016011;
                    default:
                        return Lookup.t_10016011;
                }
            }
            else if (errorCode == "10016012")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10016012;
                    case Lookup.c_lang:
                        return Lookup.c_10016012;
                    case Lookup.e_lang:
                        return Lookup.e_10016012;
                    case Lookup.j_lang:
                        return Lookup.j_10016012;
                    case Lookup.k_lang:
                        return Lookup.k_10016012;
                    case Lookup.h_lang:
                        return Lookup.h_10016012;
                    default:
                        return Lookup.t_10016012;
                }
            }
            else if (errorCode == "10016013")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10016013;
                    case Lookup.c_lang:
                        return Lookup.c_10016013;
                    case Lookup.e_lang:
                        return Lookup.e_10016013;
                    case Lookup.j_lang:
                        return Lookup.j_10016013;
                    case Lookup.k_lang:
                        return Lookup.k_10016013;
                    case Lookup.h_lang:
                        return Lookup.h_10016013;
                    default:
                        return Lookup.t_10016013;
                }
            }
            else if (errorCode == "10017002")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10017002;
                    case Lookup.c_lang:
                        return Lookup.c_10017002;
                    case Lookup.e_lang:
                        return Lookup.e_10017002;
                    case Lookup.j_lang:
                        return Lookup.j_10017002;
                    case Lookup.k_lang:
                        return Lookup.k_10017002;
                    case Lookup.h_lang:
                        return Lookup.h_10017002;
                    default:
                        return Lookup.t_10017002;
                }
            }
            else if (errorCode == "10017006")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10017006;
                    case Lookup.c_lang:
                        return Lookup.c_10017006;
                    case Lookup.e_lang:
                        return Lookup.e_10017006;
                    case Lookup.j_lang:
                        return Lookup.j_10017006;
                    case Lookup.k_lang:
                        return Lookup.k_10017006;
                    case Lookup.h_lang:
                        return Lookup.h_10017006;
                    default:
                        return Lookup.t_10017006;
                }
            }
            else if (errorCode == "10018001")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10018001;
                    case Lookup.c_lang:
                        return Lookup.c_10018001;
                    case Lookup.e_lang:
                        return Lookup.e_10018001;
                    case Lookup.j_lang:
                        return Lookup.j_10018001;
                    case Lookup.k_lang:
                        return Lookup.k_10018001;
                    case Lookup.h_lang:
                        return Lookup.h_10018001;
                    default:
                        return Lookup.t_10018001;
                }
            }
            else if (errorCode == "10018005")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10018005;
                    case Lookup.c_lang:
                        return Lookup.c_10018005;
                    case Lookup.e_lang:
                        return Lookup.e_10018005;
                    case Lookup.j_lang:
                        return Lookup.j_10018005;
                    case Lookup.k_lang:
                        return Lookup.k_10018005;
                    case Lookup.h_lang:
                        return Lookup.h_10018005;
                    default:
                        return Lookup.t_10018005;
                }
            }
            else if (errorCode == "10018006")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10018006;
                    case Lookup.c_lang:
                        return Lookup.c_10018006;
                    case Lookup.e_lang:
                        return Lookup.e_10018006;
                    case Lookup.j_lang:
                        return Lookup.j_10018006;
                    case Lookup.k_lang:
                        return Lookup.k_10018006;
                    case Lookup.h_lang:
                        return Lookup.h_10018006;
                    default:
                        return Lookup.t_10018006;
                }
            }
            else if (errorCode == "20001003")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_20001003;
                    case Lookup.c_lang:
                        return Lookup.c_20001003;
                    case Lookup.e_lang:
                        return Lookup.e_20001003;
                    case Lookup.j_lang:
                        return Lookup.j_20001003;
                    case Lookup.k_lang:
                        return Lookup.k_20001003;
                    case Lookup.h_lang:
                        return Lookup.h_20001003;
                    default:
                        return Lookup.t_20001003;
                }
            }
            else if (errorCode == "10001008")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10001008;
                    case Lookup.c_lang:
                        return Lookup.c_10001008;
                    case Lookup.e_lang:
                        return Lookup.e_10001008;
                    case Lookup.j_lang:
                        return Lookup.j_10001008;
                    case Lookup.k_lang:
                        return Lookup.k_10001008;
                    case Lookup.h_lang:
                        return Lookup.h_10001008;
                    default:
                        return Lookup.t_10001008;
                }
            }
            else if (errorCode == "10001009")
            {
                switch (lang_code)
                {
                    case Lookup.t_lang:
                        return Lookup.t_10001009;
                    case Lookup.c_lang:
                        return Lookup.c_10001009;
                    case Lookup.e_lang:
                        return Lookup.e_10001009;
                    case Lookup.j_lang:
                        return Lookup.j_10001009;
                    case Lookup.k_lang:
                        return Lookup.k_10001009;
                    case Lookup.h_lang:
                        return Lookup.h_10001009;
                    default:
                        return Lookup.t_10001009;
                }
            }
            else
            {
                return "";
            }
        }


        public string buttonCss()
        {         
            if(sys_source == "SUN")
            {
                return "col-xs-12 myButtonStyle sunButton";
            }
            else
            {
                return "col-xs-12 myButtonStyle";
            }
        }
    }
}