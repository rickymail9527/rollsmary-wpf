using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MonthlyType {
        private static List<Option> _list = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static MonthlyType() {
            _list.Add(new Option() { Key = "Agent", Title = Lang.txtAgentMonthly });
            _list.Add(new Option() { Key = "Employee", Title = Lang.txtEmployeeMonthly });
        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }

        public static List<Option> OptionsAll {
            get {
                if (_list.Count > 0 && _listAll.Count == 0) {
                    _listAll.AddRange(_list);
                    _listAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                }
                return _listAll;
            }
        }
    }
}