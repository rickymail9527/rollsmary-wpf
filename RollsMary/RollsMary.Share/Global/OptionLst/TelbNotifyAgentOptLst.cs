using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Global.OptionLst {
	public class TelbNotifyAgentOptLst {
		private static List<Option> __lst = new List<Option>();

		static TelbNotifyAgentOptLst() {
			__lst.Add(new Option() { Key = "NO_NEED", Title = Lang.txtNotifyAgent_NoNeed });
			__lst.Add(new Option() { Key = "EVERY_TIME", Title = Lang.txtNotifyAgent_EveryTime });
		}

		public static List<Option> Options { get { return __lst; } }
	}
}
