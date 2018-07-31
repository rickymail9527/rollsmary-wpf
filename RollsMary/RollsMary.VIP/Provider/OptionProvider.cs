using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace RollsMary.VIP.Provider {
    public sealed class OptionProvider : ISuggestionProvider {
        public ReadOnlyCollection<Option> OptionLst { get; }

        public OptionType OptionType { get; set; }

        public StringComparison ComparisonType { get; set; }

        public OptionProvider(IList<Option> optionLst) {
            if (optionLst?.Any() == true)
                this.OptionLst = new ReadOnlyCollection<Option>(optionLst);

            this.OptionType = OptionType.Title;
            this.ComparisonType = StringComparison.OrdinalIgnoreCase;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return OptionLst;

            Func<Option, bool> _predicate = null;

            switch (this.OptionType) {
                case OptionType.Key:
                    _predicate = op => op.Key.IndexOf(filter, this.ComparisonType) >= 0;
                    break;
                case OptionType.Title:
                    _predicate = op => op.Title.IndexOf(filter, this.ComparisonType) >= 0;
                    break;
                case OptionType.KeyOrTitle:
                    _predicate = op => op.Key.IndexOf(filter, this.ComparisonType) >= 0 || op.Title.IndexOf(filter, this.ComparisonType) >= 0;
                    break;
                default:
                    _predicate = op => false;
                    break;
            }

            return OptionLst?.Where(op => _predicate(op)).ToList();
        }
    }

    public enum OptionType {
        Key,
        Title,
        KeyOrTitle
    }
}
