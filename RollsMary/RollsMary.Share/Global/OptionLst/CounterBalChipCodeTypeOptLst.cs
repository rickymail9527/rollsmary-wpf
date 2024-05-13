using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    /// <summary>
    /// CounterBalV2-->籌碼代號List
    /// </summary>
    public class CounterBalChipCodeTypeOptLst {
        private static List<Tuple<string, string, string, string>> __lst_org = new List<Tuple<string, string, string, string>>();
        private static List<Tuple<string, string, string>> __ExcludeCageLst = new List<Tuple<string, string, string>>();

        static CounterBalChipCodeTypeOptLst() {
            __lst_org.Add(new Tuple<string, string, string, string>("aust01", "AUD", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("aust01", "AUD", "B", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("aust01", "HKD", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("aust01", "HKD", "B", ""));

            __lst_org.Add(new Tuple<string, string, string, string>("kor01", "KRW", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("kor01", "KRW", "B", ""));

            __lst_org.Add(new Tuple<string, string, string, string>("mac01", "HKDA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("mac01", "HKDB", "B", ""));

            __lst_org.Add(new Tuple<string, string, string, string>("mac01", "CNYA", "A", "80,23"));
            __lst_org.Add(new Tuple<string, string, string, string>("mac01", "CNYB", "B", "80,23"));


            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "EB", "B", "30,34"));--2018-08-13 B數去掉EB的, 因為拆了好E投櫃數表

            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "HKDCNYA", "A", "33,34,36,37,38,39,41,43,96,97"));
            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "HKDCNYB", "B", "33,34,36,37,38,39,41,43,96,97"));
            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "PHPA", "A", "33,34,36,37,38,39,41,43,96,97"));
            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "PHPB", "B", "33,34,36,37,38,39,41,43,96,97"));
            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "TWDA", "A", "43"));
            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "TWDB", "B", "43"));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "HKDA", "A", "33"));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "HKDB", "B", "33"));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "PHPA", "A", "33"));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "PHPB", "B", "33"));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "UDCA", "A", "33"));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "CNYA", "A", "33"));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "CNYB", "B", "33"));

            __lst_org.Add(new Tuple<string, string, string, string>("viet01", "HKDA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("viet01", "HKDB", "B", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("viet01", "ROLLA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("viet01", "USD", "A", "")); //2021-11-08 OP#45443 [Cage] 越南會安場館美金碼籌碼代號更新 --USD AB 共用
            __lst_org.Add(new Tuple<string, string, string, string>("viet01", "VND", "A", ""));
            // 2024-04-09 Osborn add
            __lst_org.Add(new Tuple<string, string, string, string>("viet01", "HKDCNYA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("viet01", "HKDCNYB", "B", ""));

            __lst_org.Add(new Tuple<string, string, string, string>("camb01", "HKDCNYA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("camb01", "HKDCNYB", "B", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("camb01", "USDA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("camb01", "USDB", "B", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("camb01", "HKDCNYT", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("camb01", "HKDCNYT", "B", ""));




            //2018-08-13 OP#20985 好E投櫃數表
            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "EB", "EAB", "30,34,43"));

            //Poker櫃數表
            //__lst_org.Add(new Tuple<string, string, string, string>("mac01", "POKER", "POKER", "10,21,90"));

            if (Share.Global.SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") {
                //2019-01-13 SCM V3 電投碼
                __lst_org.Add(new Tuple<string, string, string, string>("philip02", "EC", "EAB", "33"));

                //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "TB", "EAB", "30,36,43"));
                //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "EC", "EAB", "33"));
                //__lst_org.Add(new Tuple<string, string, string, string>("viet01", "TB", "EAB", "51"));
                //__lst_org.Add(new Tuple<string, string, string, string>("camb01", "TB", "EAB", "52"));
                //2019-03-17 新好E投碼只有30,34,43,, 2019-05-03 電投, 好E投加多一個場館:柬埔寨西港(CompNo = 54)
                //   __lst_org.Add(new Tuple<string, string, string, string>("camb01", "TB", "EAB", "54"));
                //2019-02-21   E城碼，新好E投碼
                //camb01
                //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "EC", "EAB", "34"));
                //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "NEB", "EAB", "30,43"));
                //__lst_org.Add(new Tuple<string, string, string, string>("camb01", "EC", "EAB", "54"));

            }

            //Exclude List
            __ExcludeCageLst.Add(new Tuple<string, string, string>("POKER", "POKER", "1000000002"));
        }

        public static List<Option> Options {
            get {
                List<Option> __lst = new List<Option>();

                foreach (var item in __lst_org.Where(q => q.Item1 == LoginInfo.wCompLocationGrp && (q.Item4.Contains(LoginInfo.wCompNo.ToString()) || string.IsNullOrEmpty(q.Item4)))) {
                    __lst.Add(new Option() { Key = item.Item2, Title = Utils.GetLangByKey(string.Concat("type_CounterChipCode_", item.Item2)) });
                }

                return __lst;
            }
        }


        public static List<Option> Options_A {
            get {
                List<Option> __lst = new List<Option>();

                foreach (var item in __lst_org.Where(q => q.Item3 == "A" && q.Item1 == LoginInfo.wCompLocationGrp && (q.Item4.Contains(LoginInfo.wCompNo.ToString()) || string.IsNullOrEmpty(q.Item4)))) {
                    __lst.Add(new Option() { Key = item.Item2, Title = Utils.GetLangByKey(string.Concat("type_CounterChipCode_", item.Item2)) });
                }

                return __lst;
            }
        }

        public static List<Option> Options_B {
            get {
                List<Option> __lst = new List<Option>();

                foreach (var item in __lst_org.Where(q => q.Item3 == "B" && q.Item1 == LoginInfo.wCompLocationGrp && (q.Item4.Contains(LoginInfo.wCompNo.ToString()) || string.IsNullOrEmpty(q.Item4)))) {
                    __lst.Add(new Option() { Key = item.Item2, Title = Utils.GetLangByKey(string.Concat("type_CounterChipCode_", item.Item2)) });
                }

                return __lst;
            }
        }

        public static List<Option> Options_EAB {
            get {
                List<Option> __lst = new List<Option>();

                foreach (var item in __lst_org.Where(q => (q.Item3 == "EAB" || q.Item3 == "TAB")  //&& q.Item1 == LoginInfo.wCompLocationGrp 
                && (q.Item4.Contains(LoginInfo.wCompNo.ToString()) || string.IsNullOrEmpty(q.Item4)))) {
                    __lst.Add(new Option() { Key = item.Item2, Title = Utils.GetLangByKey(string.Concat("type_CounterChipCode_", item.Item2)) });
                }

                return __lst;
            }
        }

        public static List<Option> Options_B_CounterBal {
            get {
                List<Option> __lst = new List<Option>();

                foreach (var item in __lst_org.Where(q => q.Item3 == "B" && q.Item1 == LoginInfo.wCompLocationGrp && (q.Item4.Contains(LoginInfo.wCompNo.ToString()) || string.IsNullOrEmpty(q.Item4)))) {
                    if (LoginInfo.wCompNo == 52 && item.Item2 == "HKDCNYT") //柬埔寨櫃數表電AB數合併，B數櫃不會出電B
                        continue;
                    __lst.Add(new Option() { Key = item.Item2, Title = Utils.GetLangByKey(string.Concat("type_CounterChipCode_", item.Item2)) });
                }

                return __lst;
            }
        }

        public static List<Option> Options_POKER {
            get {
                List<Option> __lst = new List<Option>();

                foreach (var item in __lst_org.Where(q => q.Item3 == "POKER" && q.Item1 == LoginInfo.wCompLocationGrp && (q.Item4.Contains(LoginInfo.wCompNo.ToString()) || string.IsNullOrEmpty(q.Item4)))) {
                    if (IsExculdedCage(item.Item2, item.Item3, LoginInfo.wCageCodeIn))
                        continue;
                    __lst.Add(new Option() { Key = item.Item2, Title = Utils.GetLangByKey(string.Concat("type_CounterChipCode_", item.Item2)) });
                }

                return __lst;
            }
        }

        public static List<Option> Options_DICJ {
            get {
                List<Option> __lst = new List<Option>();

                foreach (var item in __lst_org.Where(q => q.Item3 == "A" && q.Item1 == LoginInfo.wCompLocationGrp && string.IsNullOrEmpty(q.Item4))) {
                    __lst.Add(new Option() { Key = item.Item2, Title = Utils.GetLangByKey(string.Concat("type_CounterChipCode_", item.Item2)) });
                }

                return __lst;
            }
        }

        private static bool IsExculdedCage(string pChipCode, string pShowType, string pCageCodeIn) {
            return __ExcludeCageLst.Any(a => a.Item1 == pChipCode && a.Item2 == pShowType && a.Item3 == pCageCodeIn);
        }
    }
}
