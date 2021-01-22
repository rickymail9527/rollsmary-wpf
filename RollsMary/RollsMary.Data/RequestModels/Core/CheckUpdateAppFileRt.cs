using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class CheckUpdateAppFileRt : BaseListRt {

        [DataMember]
        public Dictionary<string, DateTime> wFileInfoDict { get; set; }

        [DataMember]
        public string wFolderName { get; set; }
    }
}