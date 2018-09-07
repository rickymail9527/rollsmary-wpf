using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models {
	public class SetProcessCustExternalRollModel {
		// Global
		public int wCompNo { get; set; }
		public string wCompType { get; set; }
		public string wType { get; set; }

		//Fundout 
		public long wCustomerRid { get; set; } //Rollsmary RowID
		public decimal wCapitalAmt { get; set; }
		public decimal wWinLossAmt { get; set; }

		// API Use
		public string wCustCName { get; set; }
		public string wCustomerID { get; set; } //BookCoins Unique ID
		public decimal wAmount { get; set; }

		// Mary update use
		public char wSysStage { get; set; }
		public char wSysStatus { get; set; }
		public long wCustExternalRollDtlRid { get; set; }
		public long wRollTranRid { get; set; }
		
		public long wUpdBy { get; set; }


		public long wCustExternalRollRid { get; set; }
	}
}
