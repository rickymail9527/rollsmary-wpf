using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    [ValueConversion(typeof(IList<Option>), typeof(Provider.OptionSuggestionProvider))]
    public sealed class OptionSuggestionProviderExtension : MarkupExtension, IValueConverter {
        public bool IgnoreParamIn { get; set; }

        public OptionType OptionType { get; set; }

        public StringComparison ComparisonType { get; set; }

        public OptionSuggestionProviderExtension() {
            this.IgnoreParamIn = true;
            this.OptionType = OptionType.Title;
            this.ComparisonType = StringComparison.OrdinalIgnoreCase;
        }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            return new Provider.OptionSuggestionProvider(value as IList<Option>) { OptionType = (Provider.OptionType)Enum.Parse(typeof(Provider.OptionType), this.OptionType.ToString()), ComparisonType = this.ComparisonType, IgnoreParamIn = this.IgnoreParamIn };
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }

    public enum OptionType {
        Key,
        Title,
        KeyOrTitle
    }
}
