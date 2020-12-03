using RollsMary.Share.Helper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.CER.Models {
	public class CustBuyChipRp : WebApiRpMsg {
		public long customer_rid { get; set; }
		public long session_id { get; set; }

		public CustBuyChipRp() {
			this.Reset();
		}

		public override void Reset() {
			base.Reset();
		}
	}
}