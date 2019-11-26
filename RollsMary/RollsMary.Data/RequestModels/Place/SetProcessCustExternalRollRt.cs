using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetProcessCustExternalRollRt : BaseListRt {

		[DataMember]
		public List<SetProcessCustExternalRollModel> wLst { get; set; }


	}
}