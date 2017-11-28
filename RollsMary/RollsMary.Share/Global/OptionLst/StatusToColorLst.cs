using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {
    public class StatusToColorLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_Shift = new List<Option>();
        private static List<Option> __lst_Set = new List<Option>();
        private static List<Option> __lst_Amount = new List<Option>();
        static StatusToColorLst() {
            __lst.Add(new Option() { Key = "C", Color = new SolidColorBrush(Colors.Yellow) });
            __lst.Add(new Option() { Key = "R", Color = new SolidColorBrush(Colors.LightGray) });
            __lst.Add(new Option { Key = "A", Color = new SolidColorBrush(Colors.LightGray) });
            __lst.Add(new Option { Key = "", Color = new SolidColorBrush(Colors.White) });

            __lst_Shift.Add(new Option() { Key = "3", Color = new SolidColorBrush(Colors.Cyan) });
            __lst_Shift.Add(new Option() { Key = "", Color = new SolidColorBrush(Colors.Black) });


            __lst_Set.Add(new Option() { Key = null, Color = new SolidColorBrush(Colors.Black) });
            __lst_Set.Add(new Option() { Key = "", Color = new SolidColorBrush(Colors.Red) });
            __lst_Set.Add(new Option() { Key = "C", Color = new SolidColorBrush(Colors.Black) });

            __lst_Amount.Add(new Option() { Key = "0", Color = new SolidColorBrush(Colors.Red) });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> Options_Shift {
            get {
                return __lst_Shift;
            }
        }

        public static List<Option> Options_Set {
            get {
                return __lst_Set;
            }
        }
    }
}
