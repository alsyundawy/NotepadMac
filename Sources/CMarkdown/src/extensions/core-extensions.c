#include "cmark-gfm-core-extensions.h"
#include "autolink.h"
#include "strikethrough.h"
#include "table.h"
#include "tagfilter.h"
#include "tasklist.h"
#include "registry.h"
#include "plugin.h"
#include <pthread.h>

static pthread_once_t core_extensions_once = PTHREAD_ONCE_INIT;

static int core_extensions_registration(cmark_plugin *plugin) {
  cmark_plugin_register_syntax_extension(plugin, create_table_extension());
  cmark_plugin_register_syntax_extension(plugin,
                                         create_strikethrough_extension());
  cmark_plugin_register_syntax_extension(plugin, create_autolink_extension());
  cmark_plugin_register_syntax_extension(plugin, create_tagfilter_extension());
  cmark_plugin_register_syntax_extension(plugin, create_tasklist_extension());
  return 1;
}

static void register_core_extensions_once(void) {
  cmark_register_plugin(core_extensions_registration);
}

void cmark_gfm_core_extensions_ensure_registered(void) {
  (void)pthread_once(&core_extensions_once, register_core_extensions_once);
}
