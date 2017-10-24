using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Global.OptionLst {
	public class MarketLevelTypeOptLst : OptionLstBase {
		private static List<Option> __lst = new List<Option>();

		static MarketLevelTypeOptLst() {
			if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
				__lst = Func.Get_ValueSource("MarketLevelType", false);
			}
		}
		public static List<Option> Options { get { return __lst; } }
	}
}
