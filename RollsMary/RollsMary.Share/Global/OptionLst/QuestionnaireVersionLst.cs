using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class QuestionnaireVersionLst {
        private static List<Option> __lst = new List<Option>();

        static QuestionnaireVersionLst() {
            __lst.Add(new Option() { Key = "1", Title = "1" });
            __lst.Add(new Option() { Key = "2", Title = "2" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
