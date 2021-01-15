using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetUsrSMSTel_ByCompNo_ManageRt : BaseListRt {

        [DataMember]
        public string pSMSGrp { get; set; }
    }
}