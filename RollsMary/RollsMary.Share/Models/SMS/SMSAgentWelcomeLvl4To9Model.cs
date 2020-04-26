using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models.SMS {
    public class SMSAgentWelcomeLvl4To9Model {
        public string wAgentCName { get; set; }
        public string wAgentCode_Old { get; set; } 
        public string wUpLvlAgentCName { get; set; }
        public string wUpLvlAgentCode_Old { get; set; }
        public string wUpLvlVIPAgentFollowStr { get; set; }
        public int wAgentLevel { get; set; }
        public DateTime wCreateDate { get; set; }
    }
}
