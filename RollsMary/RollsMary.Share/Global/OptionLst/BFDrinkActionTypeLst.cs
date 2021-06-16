using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
	public class BFDrinkActionTypeLst {
		private static List<Option> _lst = new List<Option>();

		static BFDrinkActionTypeLst() {

			_lst.Add(new Option() { Key = "NEW_BFPOINT", Title = Lang.global_btnAddNewBFDrink });
			_lst.Add(new Option() { Key = "NEW_BFPOINT_RTN", Title = Lang.global_btnAddNewBFDrinkRtn });

		}

		public static List<Option> Options {
			get {
				return _lst;
			}
		}
	}
}