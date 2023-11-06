using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class TelebetLocationOptLst {

        private static List<Option> _Lst = new List<Option>();
        static TelebetLocationOptLst() {

            _Lst.Add(new Option() { Key = "philippines", Title = Lang.txtTeamTargetType_Philippines });
            _Lst.Add(new Option() { Key = "vietnam", Title = Lang.txtTeamTargetType_Vietnam });



        }
        public static List<Option> LocationOptions { get { return _Lst; } }
    }
}
