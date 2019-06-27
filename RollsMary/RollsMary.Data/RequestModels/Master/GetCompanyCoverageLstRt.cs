using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetCompanyCoverageLstRt : BaseListRt {

        [DataMember]
        public long pCompNo { get; set; }
        [DataMember]
        public string pName { get; set; }
        [DataMember]
        public char pStatus { get; set; }

      
    }
}