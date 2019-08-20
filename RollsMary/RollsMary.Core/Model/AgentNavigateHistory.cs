using RollsMary.Base.View;

namespace RollsMary.Core.Model {

    public class AgentNavigateHistory : NavigateHistory {
        private string __agentCode = "";
        private string __agentName = "";
        //private object __agentSummaryData = null;
        private string __agentCodeDisplay = "";
        private string __agentCodeSrc = "";
        private string __agentCodeOld = "";

        /// <summary>
        /// Parameter for Agent Search
        /// </summary>
        public string pAgentCode {
            get { return __agentCode; }
            set {
                __agentCode = value;
                RaisePropertyChanged("pAgentCode");
            }
        }

        public string AgentName {
            get { return __agentName; }
            set {
                __agentName = value;
                RaisePropertyChanged("AgentName");
            }
        }

        public string AgentCodeDisplay {
            get { return __agentCodeDisplay; }
            set {
                __agentCodeDisplay = value;
                RaisePropertyChanged("AgentCodeDisplay");
            }
        }

        public string AgentCodeSrc {
            get { return __agentCodeSrc; }
            set {
                __agentCodeSrc = value;
                RaisePropertyChanged("AgentCodeSrc");
            }
        }

        public string AgentCodeOld {
            get { return __agentCodeOld; }
            set {
                __agentCodeOld = value;
                RaisePropertyChanged("AgentCodeOld");
            }
        }

        //public object AgentSummaryData {
        //    get { return __agentSummaryData; }
        //    set { __agentSummaryData = value; }
        //}
    }
}