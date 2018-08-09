using RollsMary.Share.Models;
using System.Collections.Generic;
namespace RollsMary.Share.Global.OptionLst {

    public class AgentTypeTagLst {

        private static List<Option> __lst = new List<Option>();

        static AgentTypeTagLst() {
            //__lst.Add(new Option() { Key = "AGENT", Title = Lang.wAgent });
            //__lst.Add(new Option() { Key = "AUTH", Title = Lang.wAuthoize });// txtTransferCard
            //__lst.Add(new Option() { Key = "STORE", Title = Lang.txtTransferCard });


        }

        public static List<Option> Options { get { return __lst; } }

    }


}
