import { dateFnsLocalizer, DateLocalizer } from 'react-big-calendar';

import { format, parse, startOfWeek, getDay } from 'date-fns';

// @ ts-ignore
import { es } from 'date-fns/locale';

const locales = {
  es,
};

export const localizer: DateLocalizer = dateFnsLocalizer({
  format,
  parse,
  startOfWeek,
  getDay,
  locales,
});
