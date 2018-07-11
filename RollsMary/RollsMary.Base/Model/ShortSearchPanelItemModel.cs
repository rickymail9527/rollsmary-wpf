using RollsMary.Base.ViewModel.UserControls;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Base.Model {
    public class ShortSearchPanelItemModel {
        public string ItemTitle { get; set; }
        public string ItemValue { get; set; }
        public string ItemKey { get; set; }

        private bool __IsAgentItem = false;

        public bool IsAgentItem {
            get { return __IsAgentItem; }
            set { __IsAgentItem = value; }
        }

        private bool __IsReOptionButton = false;
        public bool IsReOptionButton {
            get { return __IsReOptionButton; }
            set { __IsReOptionButton = value; }
        }

        public string Desc {
            get {
                if (IsAgentItem) {
                    return ItemValue;
                }
                return string.IsNullOrEmpty(ItemTitle) ? ItemValue : string.Format("{0}:{1}", ItemTitle, ItemValue);
            }
        }
        public string AgentLabel {
            get {
                return string.Format("{0}： ", ItemTitle);
            }
        }

        public UcAgentViewModel UcAgentCdVM { get; set; }



    }
}
