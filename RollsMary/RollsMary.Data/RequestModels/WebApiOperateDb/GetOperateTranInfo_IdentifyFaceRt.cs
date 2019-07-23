using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {

    [DataContract]
    public class GetOperateTranInfo_IdentifyFaceRt : BaseListRt {

        [DataMember]
        public List<OpTableCodeKeyModel> pLst { get; set; }




    }
}