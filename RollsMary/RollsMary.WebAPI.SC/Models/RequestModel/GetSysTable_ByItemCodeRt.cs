using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{

    [DataContract]
    public class GetSysTable_ByItemCodeRt : BaseListRt {

        [DataMember]
        public string pItemCode { get; set; }
    }
}