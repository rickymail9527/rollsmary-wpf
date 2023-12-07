using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetIdentifyFaceListRt : Share.Models.BaseRt {
        [DataMember]
        public List<string> pFaceIdList { get; set; }


    }
}
