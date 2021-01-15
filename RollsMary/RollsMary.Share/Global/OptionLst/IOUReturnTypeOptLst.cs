using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IOUReturnTypeOptLst {
        private static List<Option> _list = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static IOUReturnTypeOptLst() {
            _list.Add(new Option() { Key = "M", Title = Lang.txtMarkerReturnTypeM });
            _list.Add(new Option() { Key = "C", Title = Lang.txtMarkerReturnTypeC });
            _list.Add(new Option() { Key = "R", Title = Lang.txtMarkerReturnTypeR });
            _list.Add(new Option() { Key = "W", Title = Lang.txtMarkerReturnTypeW });
            _list.Add(new Option() { Key = "S", Title = Lang.txtMarkerReturnTypeS });
            _list.Add(new Option() { Key = "T", Title = Lang.txtMarkerReturnTypeT });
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