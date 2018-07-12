using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetCompanyGPSLstRt : BaseListRt {

        [DataMember]
        public long pCompanyRid { get; set; }

    }
}