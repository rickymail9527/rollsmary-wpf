using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_GetLookUpByTypeListRt : BaseRt {
        [DataMember]
        public List<SC_LookUpByTypeModel> Type_Data { get; set; }
        [DataMember]
        public string wLangCd { get; set; }

    }
}