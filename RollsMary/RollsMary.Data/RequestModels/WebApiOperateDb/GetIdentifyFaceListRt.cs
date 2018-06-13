using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class GetIdentifyFaceListRt : Share.Models.BaseRt {
        [DataMember]
        public List<string> pFaceIdList { get; set; }


    }
}
