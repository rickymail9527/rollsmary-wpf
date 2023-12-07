using RollsMary.Data.DataContext.MarkerContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetMAgentByCodeInRp : BaseRp {
        [DataMember]
        public GetAgentByCodeInResult m_result { get; set; }
		
		
    }
}