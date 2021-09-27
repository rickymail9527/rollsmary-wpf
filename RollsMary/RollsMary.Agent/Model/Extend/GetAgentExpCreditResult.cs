using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Agent.AgentService {
	public partial class GetAgentExpCreditResult {
		bool _rtn = false;
		public bool wUnlimitedCredit {
			get {
				if (wExpCreditAmt == -999) { 
					_rtn = true;
				} else {
					_rtn = false;
				}
				return _rtn;
			}
			set {
				if ((bool)value) {
					wExpCreditAmt = -999;
					wCreditEditable = false;
                } else {
					wExpCreditAmt = 0;
					wCreditEditable = true;
				}
				_rtn = value;
				RaisePropertyChanged("wUnlimitedCredit");
			}
		}

		public bool wCreditEditable {
			get {
				if (wExpCreditAmt == -999) { 
					_rtn = false;
				} else {
					_rtn = true;
				}
				return _rtn;
			}
			set {
				_rtn = value;
				RaisePropertyChanged("wCreditEditable");
			}
		}
	}
}