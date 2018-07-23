
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetAgentTypeImportDtlResult {
        private string _wIsUnique = "N";
        private string _wIsMatchAgentCode_Old = "N";
        private string _wIsMatchDBRecord = "N";
        private string _wIsValid = "N";

        [DataMember]
        public string wIsUnique {
            get { return _wIsUnique; }
            set { _wIsUnique = value; }
        }
        [DataMember]
        public string wIsMatchAgentCode_Old {
            get { return _wIsMatchAgentCode_Old; }
            set { _wIsMatchAgentCode_Old = value; }
        }

        [DataMember]
        public string wIsMatchDBRecord {
            get { return _wIsMatchDBRecord; }
            set { _wIsMatchDBRecord = value; }
        }

        [DataMember]
        public string wIsValid {
            get { return _wIsValid; }
            set { _wIsValid = value; }
        }
    }
}

