using System;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Markup {
    public sealed class FalseExtension : MarkupExtension {
        public override object ProvideValue(IServiceProvider serviceProvider) {
            return false;
        }
    }
}
