using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetCompanyCoverageRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

    }
}