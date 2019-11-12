using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentGamblersOptLst {
		private static List<Option> _list = new List<Option>();
		private static List<Option> _listAll = new List<Option>();

		static AgentGamblersOptLst() {
			_list.Add(new Option() { Key = "AGENT", Title = Lang.wAgent });
			_list.Add(new Option() { Key = "GAMBLERS", Title = Lang.txtPlayer });
		}

		public static List<Option> Options {
			get {
				return _list;
			}
		}

		public static List<Option> OptionsAll {
			get {
				if (_list.Count > 0 && _listAll.Count == 0) {
					_listAll.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });
					_listAll.AddRange(_list);
				}
				return _listAll;
			}
		}
	}
}