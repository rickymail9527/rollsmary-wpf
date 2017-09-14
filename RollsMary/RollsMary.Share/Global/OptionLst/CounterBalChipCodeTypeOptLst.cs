using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    /// <summary>
    /// CounterBalV2-->籌碼代號List
    /// </summary>
    public class CounterBalChipCodeTypeOptLst {
        private static List<Tuple<string, string, string, string>> __lst_org = new List<Tuple<string, string, string, string>>();

        static CounterBalChipCodeTypeOptLst() {
            __lst_org.Add(new Tuple<string, string, string, string>("aust01", "AUD", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("aust01", "AUD", "B", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("aust01", "HKD", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("aust01", "HKD", "B", ""));

            __lst_org.Add(new Tuple<string, string, string, string>("kor01", "KRW", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("kor01", "KRW", "B", ""));

            __lst_org.Add(new Tuple<string, string, string, string>("mac01", "HKDA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("mac01", "HKDB", "B", ""));

            __lst_org.Add(new Tuple<string, string, string, string>("mac01", "CNYA", "A", "27,80"));
            __lst_org.Add(new Tuple<string, string, string, string>("mac01", "CNYB", "B", "27,80"));

            __lst_org.Add(new Tuple<string, string, string, string>("philip01", "CNYA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("philip01", "CNYB", "B", ""));

            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "HKDCNYA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "HKDCNYB", "B", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "PHPA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("philip02", "PHPB", "B", ""));
            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "TWDA", "A", ""));
            //__lst_org.Add(new Tuple<string, string, string, string>("philip02", "TWDB", "B", ""));

            __lst_org.Add(new Tuple<string, string, string, string>("viet01", "HKDCNYA", "A", ""));
            __lst_org.Add(new Tuple<string, string, string, string>("viet01", "HKDCNYB", "B", ""));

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

    }
}