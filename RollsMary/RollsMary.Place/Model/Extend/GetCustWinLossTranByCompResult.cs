using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Place.PlaceService {
	public partial class GetCustWinLossTranByCompResult {
		public bool wShowMarketLevelType {
			get {
				bool _rtn = false;
                if ((wMarketLevelType ?? "EMPTY") != "EMPTY")
					_rtn = true;
				return _rtn;
			}
		}
		
	}
}
