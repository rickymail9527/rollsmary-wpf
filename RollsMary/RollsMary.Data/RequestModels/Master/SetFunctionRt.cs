using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetFunctionRt : BaseRt {

        [DataMember]
        public List<GetFunction_ByFunctionCdResult> pFunctionData { get; set; }
    }
}