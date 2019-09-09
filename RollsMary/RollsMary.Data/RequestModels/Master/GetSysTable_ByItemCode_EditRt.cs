using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetSysTable_ByItemCode_EditRt : BaseListRt {

        [DataMember]
        public string pItemCode { get; set; }
    }
}