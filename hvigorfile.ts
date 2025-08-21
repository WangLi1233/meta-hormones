import { appTasks, OhosPluginId, OhosAppContext } from '@ohos/hvigor-ohos-plugin';
import { hvigor, FileUtil, getNode } from '@ohos/hvigor';
import path from "path";

const currentNode = getNode(__filename);

hvigor.nodesEvaluated(() => {

  const context = currentNode.getContext(OhosPluginId.OHOS_APP_PLUGIN) as OhosAppContext;

  const products = context.getBuildProfileOpt()["app"]["products"]

  const productName = context.getCurrentProduct().getProductName()

  for (let i = 0; i < products.length; i++) {
    if (products[i]["name"] === productName) {
      const json5FilePath = path.resolve(context.getProjectPath(), 'runScriptFile/config.txt');
      FileUtil.ensureFileSync(json5FilePath);
      FileUtil.writeFileSync(json5FilePath, JSON.stringify(products[i]["bundleName"]));
      const jsonContent = FileUtil.readJson5(json5FilePath);
      console.log(`Read JSON5 content: ${JSON.stringify(jsonContent, null, 2)}`);
    }
  }
})


export default {
  system: appTasks, /* Built-in plugin of Hvigor. It cannot be modified. */
  plugins: []         /* Custom plugin to extend the functionality of Hvigor. */
}
