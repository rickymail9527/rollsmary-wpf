using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Marketing.Model {

    public class TeamAgentModel : Base.ViewModel.ViewModelBase {

        private string __wTeam;
        private string __wTotal;
        private string __wShare;
        private string __wAgent;
        private string __wPlayer;

        public string wTeam { get { return __wTeam; } set { Set(() => wTeam, ref __wTeam, value); } }
        public string wTotal { get { return __wTotal; } set { Set(() => wTotal, ref __wTotal, value); } }
        public string wShare { get { return __wShare; } set { Set(() => wShare, ref __wShare, value); } }
        public string wAgent { get { return __wAgent; } set { Set(() => wAgent, ref __wAgent, value); } }
        public string wPlayer { get { return __wPlayer; } set { Set(() => wPlayer, ref __wPlayer, value); } }
    }

    public class TargetRollingModel : Base.ViewModel.ViewModelBase {

        private decimal __wTTLRolling_expect;
        private decimal __wTTLRolling_actual;
        private decimal __wTTLRolling_compare;
        private decimal __wTTLRolling_adjust;
        private decimal __wTTLRolling_diff;

        private decimal __wIOURolling_expect;
        private decimal __wIOURolling_actual;
        private decimal __wIOURolling_compare;
        private decimal __wIOURolling_adjust;
        private decimal __wIOURolling_diff;

        private decimal __wHKDRolling_expect;
        private decimal __wHKDRolling_actual;
        private decimal __wHKDRolling_compare;
        private decimal __wHKDRolling_adjust;
        private decimal __wHKDRolling_diff;

        private decimal __wCNYRolling_expect;
        private decimal __wCNYRolling_actual;
        private decimal __wCNYRolling_compare;
        private decimal __wCNYRolling_adjust;
        private decimal __wCNYRolling_diff;

        private decimal __wOperateRolling_expect;
        private decimal __wOperateRolling_actual;
        private decimal __wOperateRolling_compare;
        private decimal __wOperateRolling_adjust;
        private decimal __wOperateRolling_diff;

        private string __wDatePeriod;

        public decimal wTTLRolling_expect { get { return __wTTLRolling_expect; } set { Set(() => wTTLRolling_expect, ref __wTTLRolling_expect, value); } }
        public decimal wTTLRolling_actual { get { return __wTTLRolling_actual; } set { Set(() => wTTLRolling_actual, ref __wTTLRolling_actual, value); } }
        public decimal wTTLRolling_compare { get { return __wTTLRolling_compare; } set { Set(() => wTTLRolling_compare, ref __wTTLRolling_compare, value); } }
        public decimal wTTLRolling_adjust { get { return __wTTLRolling_adjust; } set { Set(() => wTTLRolling_adjust, ref __wTTLRolling_adjust, value); } }
        public decimal wTTLRolling_diff { get { return __wTTLRolling_diff; } set { Set(() => wTTLRolling_diff, ref __wTTLRolling_diff, value); } }

        public decimal wIOURolling_expect { get { return __wIOURolling_expect; } set { Set(() => wIOURolling_expect, ref __wIOURolling_expect, value); } }
        public decimal wIOURolling_actual { get { return __wIOURolling_actual; } set { Set(() => wIOURolling_actual, ref __wIOURolling_actual, value); } }
        public decimal wIOURolling_compare { get { return __wIOURolling_compare; } set { Set(() => wIOURolling_compare, ref __wIOURolling_compare, value); } }
        public decimal wIOURolling_adjust { get { return __wIOURolling_adjust; } set { Set(() => wIOURolling_adjust, ref __wIOURolling_adjust, value); } }
        public decimal wIOURolling_diff { get { return __wIOURolling_diff; } set { Set(() => wIOURolling_diff, ref __wIOURolling_diff, value); } }

        public decimal wHKDRolling_expect { get { return __wHKDRolling_expect; } set { Set(() => wHKDRolling_expect, ref __wHKDRolling_expect, value); } }
        public decimal wHKDRolling_actual { get { return __wHKDRolling_actual; } set { Set(() => wHKDRolling_actual, ref __wHKDRolling_actual, value); } }
        public decimal wHKDRolling_compare { get { return __wHKDRolling_compare; } set { Set(() => wHKDRolling_compare, ref __wHKDRolling_compare, value); } }
        public decimal wHKDRolling_adjust { get { return __wHKDRolling_adjust; } set { Set(() => wHKDRolling_adjust, ref __wHKDRolling_adjust, value); } }
        public decimal wHKDRolling_diff { get { return __wHKDRolling_diff; } set { Set(() => wHKDRolling_diff, ref __wHKDRolling_diff, value); } }

        public decimal wCNYRolling_expect { get { return __wCNYRolling_expect; } set { Set(() => wCNYRolling_expect, ref __wCNYRolling_expect, value); } }
        public decimal wCNYRolling_actual { get { return __wCNYRolling_actual; } set { Set(() => wCNYRolling_actual, ref __wCNYRolling_actual, value); } }
        public decimal wCNYRolling_compare { get { return __wCNYRolling_compare; } set { Set(() => wCNYRolling_compare, ref __wCNYRolling_compare, value); } }
        public decimal wCNYRolling_adjust { get { return __wCNYRolling_adjust; } set { Set(() => wCNYRolling_adjust, ref __wCNYRolling_adjust, value); } }
        public decimal wCNYRolling_diff { get { return __wCNYRolling_diff; } set { Set(() => wCNYRolling_diff, ref __wCNYRolling_diff, value); } }

        public decimal wOperateRolling_expect { get { return __wOperateRolling_expect; } set { Set(() => wOperateRolling_expect, ref __wOperateRolling_expect, value); } }
        public decimal wOperateRolling_actual { get { return __wOperateRolling_actual; } set { Set(() => wOperateRolling_actual, ref __wOperateRolling_actual, value); } }
        public decimal wOperateRolling_compare { get { return __wOperateRolling_compare; } set { Set(() => wOperateRolling_compare, ref __wOperateRolling_compare, value); } }
        public decimal wOperateRolling_adjust { get { return __wOperateRolling_adjust; } set { Set(() => wOperateRolling_adjust, ref __wOperateRolling_adjust, value); } }
        public decimal wOperateRolling_diff { get { return __wOperateRolling_diff; } set { Set(() => wOperateRolling_diff, ref __wOperateRolling_diff, value); } }

        public string wDatePeriod { get { return __wDatePeriod; } set { Set(() => wDatePeriod, ref __wDatePeriod, value); } }
    }

    public class TeamTargetRolling : Base.ViewModel.ViewModelBase {
        private string __wGroupID;
        private string __wTeamName;
        private string __wMemberCount;
        private TargetRollingModel __wDtl;

        public string wGroupID { get { return __wGroupID; } set { Set(() => wGroupID, ref __wGroupID, value); } }
        public string wTeamName { get { return __wTeamName; } set { Set(() => wTeamName, ref __wTeamName, value); } }
        public string wMemberCount { get { return __wMemberCount; } set { Set(() => wMemberCount, ref __wMemberCount, value); } }
        public TargetRollingModel wDtl { get { return __wDtl; } set { Set(() => wDtl, ref __wDtl, value); } }
    }
}
