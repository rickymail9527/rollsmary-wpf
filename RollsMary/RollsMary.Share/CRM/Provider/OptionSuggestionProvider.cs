using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace RollsMary.Share.CRM.Provider {
    public sealed class OptionSuggestionProvider : ReadOnlyCollection<Option>, ISuggestionProvider {
        public bool IgnoreParamIn { get; set; }

        public OptionType OptionType { get; set; }

        public StringComparison ComparisonType { get; set; }

        public OptionSuggestionProvider(IList<Option> optionLst) : base(optionLst ?? new List<Option>()) {
            this.IgnoreParamIn = true;
            this.OptionType = OptionType.Title;
            this.ComparisonType = StringComparison.OrdinalIgnoreCase;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            paramIn = string.IsNullOrWhiteSpace(paramIn) ? string.Empty : paramIn.ToUpper().Trim();

            if (string.IsNullOrWhiteSpace(filter)) return this.Where(op => op.IsEnabled).Where(op => IgnoreParamIn || op.Key == paramIn);

            Func<Option, bool> _predicate = null;

            switch (this.OptionType) {
                case OptionType.Key:
                    _predicate = op => (op.Key ?? string.Empty).IndexOf(filter, this.ComparisonType) >= 0;
                    break;
                case OptionType.Title:
                    _predicate = op => (op.Title ?? string.Empty).IndexOf(filter, this.ComparisonType) >= 0;
                    break;
                case OptionType.KeyOrTitle:
                    _predicate = op => (op.Key ?? string.Empty).IndexOf(filter, this.ComparisonType) >= 0 || (op.Title ?? string.Empty).IndexOf(filter, this.ComparisonType) >= 0;
                    break;
                default:
                    _predicate = op => false;
                    break;
            }

            return this.Where(op => op.IsEnabled && _predicate(op)).Where(op => IgnoreParamIn || op.Key == paramIn).ToList();
        }
    }

    public enum OptionType {
        Key,
        Title,
        KeyOrTitle
    }
}
