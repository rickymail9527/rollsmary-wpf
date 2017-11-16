using RollsMary.Base.Model;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Base.Helpers {
    public class ShortSearchPanelDataTemplateSelector : DataTemplateSelector {
        public override DataTemplate SelectTemplate(object item, DependencyObject container) {
            if (item != null && item is ShortSearchPanelItemModel) {
                ShortSearchPanelItemModel p = item as ShortSearchPanelItemModel;
                if (p.IsAgentItem) {
                    return Application.Current.FindResource("shortSearchPanel_agent_template") as DataTemplate;
                } else if (p.IsReOptionButton) {
                    return Application.Current.FindResource("ReOptionButton") as DataTemplate;
                }                
                else {
                    return Application.Current.FindResource("shortSearchPanel_template") as DataTemplate;
                }
            } else {
                return Application.Current.FindResource("shortSearchPanel_template") as DataTemplate;
            }

        }
    }
}
