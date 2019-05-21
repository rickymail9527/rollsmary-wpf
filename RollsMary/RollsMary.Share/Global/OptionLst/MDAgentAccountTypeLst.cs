using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
	public class MDAgentAccountTypeLst {
		private static List<Option> _lst = new List<Option>();

		static MDAgentAccountTypeLst() {

			_lst.Add(new Option() { Key = "CREDIT_ACCOUNT", Title = Lang.txtCreditAccount });
			_lst.Add(new Option() { Key = "CASH_ACCOUNT", Title = Lang.txtCashAccount });

		}

		public static List<Option> Options {
			get {
				return _lst;
			}
		}
	}
}