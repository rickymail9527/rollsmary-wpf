using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RoveTransactionCodeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static RoveTransactionCodeOptLst() {
            //__lst.Add(new Option { Key = "A", Title = Lang.ROVE_TRAN_TYPE_A });
            //__lst.Add(new Option { Key = "B", Title = Lang.ROVE_TRAN_TYPE_B });
            //__lst.Add(new Option { Key = "C", Title = Lang.ROVE_TRAN_TYPE_C });
            __lst.Add(new Option { Key = "D", Title = "D. " + Lang.ROVE_TRAN_TYPE_D });
            __lst.Add(new Option { Key = "E", Title = "E. " + Lang.ROVE_TRAN_TYPE_E });
            //__lst.Add(new Option { Key = "F", Title = Lang.ROVE_TRAN_TYPE_F });
            //__lst.Add(new Option { Key = "G", Title = Lang.ROVE_TRAN_TYPE_G });
            //__lst.Add(new Option { Key = "H", Title = Lang.ROVE_TRAN_TYPE_H });
            //__lst.Add(new Option { Key = "K", Title = Lang.ROVE_TRAN_TYPE_K });
            //__lst.Add(new Option { Key = "L", Title = Lang.ROVE_TRAN_TYPE_L });
            //__lst.Add(new Option { Key = "M", Title = Lang.ROVE_TRAN_TYPE_M });
            __lst.Add(new Option { Key = "N", Title = "N. " + Lang.ROVE_TRAN_TYPE_N });
            //__lst.Add(new Option { Key = "O", Title = Lang.ROVE_TRAN_TYPE_O });
            __lst.Add(new Option { Key = "P", Title = "P. " + Lang.ROVE_TRAN_TYPE_P });
            //__lst.Add(new Option { Key = "Q", Title = Lang.ROVE_TRAN_TYPE_Q });
            //__lst.Add(new Option { Key = "R", Title = Lang.ROVE_TRAN_TYPE_R });
            //__lst.Add(new Option { Key = "S", Title = Lang.ROVE_TRAN_TYPE_S });
            //__lst.Add(new Option { Key = "T", Title = Lang.ROVE_TRAN_TYPE_T });
            //__lst.Add(new Option { Key = "U", Title = Lang.ROVE_TRAN_TYPE_U });

            __lstAll.Add(new Models.Option { Key = "", Title = "--- " + Lang.txtStatusPlsSelect + " ---" });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}