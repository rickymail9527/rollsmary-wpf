using CRM.Booking.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Booking.ItemsFilter {
    public class OptionLstFilter : IItemsFilter {
        public IEnumerable Fitted(IEnumerable itemsSource, string text) {
            var list = itemsSource as IEnumerable<Option>;
            if (itemsSource != null && list == null)
                throw new Exception($"{itemsSource.GetType()} can't implicit to {typeof(IEnumerable<Option>)}");

            return string.IsNullOrWhiteSpace(text) ? itemsSource : list?.Where(item => item.Title.Contains(text));
        }
    }
}
