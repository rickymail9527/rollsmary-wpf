using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentContactMethodLst {
        private static List<Option> __lst = new List<Option>();
		private static List<Option> __lstAll = new List<Option>();

		static AgentContactMethodLst() {
			__lst.Add(new Option() { Key = "PHONE", Title = Lang.txtPhone });
			__lst.Add(new Option() { Key = "MEETING", Title = Lang.txtMeeting });
            __lst.Add(new Option() { Key = "ENTRY", Title = Lang.txtEntryContact });
            __lst.Add(new Option() { Key = "DITIGITAL", Title = Lang.txtDigitalCommunication });
            __lst.Add(new Option() { Key = "DINNER", Title = Lang.txtDinner });
            __lst.Add(new Option() { Key = "ENTERTAIN", Title = Lang.txtEntertain });

            __lstAll.Add(new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 });
			__lstAll.AddRange(__lst);
		}

        public static List<Option> Options { get { return __lst; } }
		
		public static List<Option> OptionsAll {
			get {
				return __lstAll;
			}
		}
	}
}