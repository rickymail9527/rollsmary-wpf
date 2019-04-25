using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SpIOUReturnTypeOptLst {
        private static List<Option> _list = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static SpIOUReturnTypeOptLst() {
            /*
            Add("", "  ");
            Add("M", Lang.ReturnType_M);
            Add("C", Lang.ReturnType_C);
            Add("R", Lang.ReturnType_R);
            Add("W", Lang.ReturnType_W);
             */
            _list.Add(new Option() { Key = "M", Title = Lang.txtMarkerReturnTypeM });
            _list.Add(new Option() { Key = "C", Title = Lang.txtMarkerReturnTypeC });
            _list.Add(new Option() { Key = "R", Title = Lang.txtMarkerReturnTypeR });
            _list.Add(new Option() { Key = "W", Title = Lang.txtMarkerReturnTypeW });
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
                    _listAll.Add(new Option() { Key = "", Title = "" });
                }
                return _listAll;
            }
        }
    }
}