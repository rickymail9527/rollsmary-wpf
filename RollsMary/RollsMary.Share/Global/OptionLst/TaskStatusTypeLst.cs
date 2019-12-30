using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class TaskStatusTypeLst {
        private static List<Option> __lst = new List<Option>();
        
        static TaskStatusTypeLst() {
            __lst.Add(new Option() { Key = "True", Title = Lang.global_txtInProgress, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "False", Title = Lang.global_txtProgressFinished, Color = new SolidColorBrush(Colors.Green) });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}