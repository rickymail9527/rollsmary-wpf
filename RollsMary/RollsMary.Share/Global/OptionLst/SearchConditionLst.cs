using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class SearchConditionLst {
        private static List<Option> __lstText = new List<Option>();
        private static List<Option> __lstList = new List<Option>();
        private static List<Option> __lstDate = new List<Option>();
        private static List<Option> __lstNum = new List<Option>();

        static SearchConditionLst() {

            __lstText.Add(new Option { Key = "EQUAL", Title = Lang.typeEQUAL });
            __lstText.Add(new Option { Key = "LIKE", Title = Lang.typeIN });

            __lstList.Add(new Option { Key = "EQUAL", Title = Lang.typeEQUAL });
            __lstList.Add(new Option { Key = "IN", Title = Lang.typeIN });
            __lstList.Add(new Option { Key = "NOTIN", Title = Lang.typeNOTIN });

            __lstDate.Add(new Option { Key = "EQUAL", Title = Lang.typeEQUAL });
            __lstDate.Add(new Option { Key = "MORETHAN", Title = Lang.typeMORETHAN });
            __lstDate.Add(new Option { Key = "LESSTHAN", Title = Lang.typeLESSTHAN });

            __lstNum.Add(new Option { Key = "EQUAL", Title = Lang.typeEQUAL });
            __lstNum.Add(new Option { Key = "MORETHAN", Title = Lang.typeMORETHAN });
            __lstNum.Add(new Option { Key = "LESSTHAN", Title = Lang.typeLESSTHAN });

        }

        public static List<Option> Options_Text {
            get {
                return __lstText;
            }
        }
        public static List<Option> Options_List {
            get {
                return __lstList;
            }
        }
        public static List<Option> Options_Date {
            get {
                return __lstDate;
            }
        }
        public static List<Option> Options_Num {
            get {
                return __lstNum;
            }
        }

    }
}
