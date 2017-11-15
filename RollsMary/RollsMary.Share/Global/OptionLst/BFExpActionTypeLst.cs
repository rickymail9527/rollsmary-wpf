using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
	public class BFExpActionTypeLst {
		private static List<Option> _lst = new List<Option>();

		static BFExpActionTypeLst() {

			_lst.Add(new Option() { Key = "NEW_BFEXP", Title = Lang.global_btnAddNewBFExp });
			_lst.Add(new Option() { Key = "NEW_BFEXP_RTN", Title = Lang.global_btnAddNewBFExpRtn });

		}

		public static List<Option> Options {
			get {
				return _lst;
			}
		}
	}
}