using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetProcessCustExternalRollRt : BaseRt {
		
		[DataMember]
		public List<SetProcessCustExternalRollModel> wLst { get; set; }

		
	}
}