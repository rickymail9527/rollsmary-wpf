using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetLDAPRt : BaseListRt {

        [DataMember]
        public List<string> pUsrLst { get; set; }



    }
}