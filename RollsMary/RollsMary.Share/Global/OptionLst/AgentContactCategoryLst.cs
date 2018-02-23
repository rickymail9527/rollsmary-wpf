using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentContactCategoryLst {
        private static List<Option> __lst = new List<Option>();
		private static List<Option> __lstAll = new List<Option>();

		static AgentContactCategoryLst() {
			__lst.Add(new Option() { Key = "CREDIT", Title = Lang.txtCashType_Credit });
			__lst.Add(new Option() { Key = "CUST_STATUS", Title = Lang.txtCustStatus });
			__lst.Add(new Option() { Key = "NON_COMPLIANCE", Title = Lang.txtNonCompliance });
			__lst.Add(new Option() { Key = "PROD_INTRO", Title = Lang.txtProductIntroduce });
			__lst.Add(new Option() { Key = "ENTERTAINMENT", Title = Lang.txtEntertainment });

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