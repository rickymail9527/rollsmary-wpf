using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetCustExternalRollSettleRt : BaseListRt {

		[DataMember]
		public long pCustExternalRollRid { get; set; }

		[DataMember]
		public decimal pCustWinLossAmt { get; set; }

		[DataMember]
		public long pUpdby { get; set; }

	}
}