using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Agent.AgentService
{
    public partial class GetAgentCardInfoResult
    {
        private bool _IsTelNoEnabled;

        public bool IsTelNoEnabled
        {
            get
            {

                return _IsTelNoEnabled;
            }
            set {
                _IsTelNoEnabled = value;
                RaisePropertyChanged("IsTelNoEnabled");
            }
        }
    }
}
