using RollsMary.Data.DataContext.OthersContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class SetIOUWarnRt : BaseRt {

        [DataMember]
        public List<GetIOUWarnSMSResult> pData { get; set; }
    }
}