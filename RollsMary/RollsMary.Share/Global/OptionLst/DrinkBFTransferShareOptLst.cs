using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Global.OptionLst {
    public class DrinkBFTransferShareOptLst {
        private static List<Option> _lst = new List<Option>();

        static DrinkBFTransferShareOptLst() {
            _lst.Add(new Option() { Key = "A", Title = Lang.txtAll });
            _lst.Add(new Option() { Key = "True", Title = Lang.txtShareExpOnly });
            _lst.Add(new Option() { Key = "False", Title = Lang.txtNonShareExpOnly });
        }

        public static List<Option> Options {
            get {
                for(int i = _lst.Count - 1; i >= 0; i--) {
                    if(_lst[i].Key == "A") {
                        _lst.RemoveAt(i);
                    }
                }
                return _lst;
            }
        }
        public static List<Option> OptionsAll {
            get {
                if(_lst.Find(e => e.Key == "A") == null) {
                    _lst.Add(new Option() { Key = "A", Title = Lang.txtAll });
                }
                return _lst;
            }
        }
    }
}
