using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Global.Constants
{
    public class AgentAchievement
    {
        public const string SHOW_TYPE_A = "A";
        public const string SHOW_TYPE_B = "B";
        public const string SHOW_TYPE_OPERATING = "Y";
        public const string SHOW_TYPE_FOREIGN = "F";
        public static readonly HashSet<string> SHOW_TYPE_LIST = new HashSet<string> { SHOW_TYPE_A, SHOW_TYPE_B, SHOW_TYPE_OPERATING, SHOW_TYPE_FOREIGN };

        public const string ROLLING = "Rolling";
        public const string WIN_LOSS = "WinLoss";
    }
}
