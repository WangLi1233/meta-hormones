import fs, { ListFileOptions, ReadOptions, ReadTextOptions, WriteOptions } from '@ohos.file.fs';
import { BusinessError } from '@kit.BasicServicesKit';
import { StrHelper } from './StrHelper';
import { LogUtil } from './LogUtil';

/**
 * 文件操作相关工具类
 */
export class FileUtil {
  static readonly separator: string = '/';

  private constructor() {
  }

  /**
   * 获取文件目录下的文件夹路径或文件路径。
   * @param dirPath 文件路径,支持完整路径 和 相对路径（download/wps/doc）。dirPath传空表示根目录
   * @param fileName 文件名（test.text）
   * @returns
   */
  static async getFilesDirPath(dirPath: string, fileName?: string): Promise<string> {
    let filePath = getContext().filesDir; //根目录
    if (StrHelper.isNotBlank(dirPath)) {
      if (StrHelper.startsWith(dirPath, filePath)) { //路径中包含根目录，是完整路径。
        filePath = dirPath;
      } else { //路径中不包含根目录，拼接成完整路径。
        filePath = filePath + FileUtil.separator + dirPath;
      }
      if (!FileUtil.accessSync(filePath)) {
        await FileUtil.mkdir(filePath) //如果文件夹不存在就创建
      }
    }
    if (StrHelper.isNotBlank(fileName)) {
      filePath = filePath + FileUtil.separator + fileName;
    }
    return filePath;
  }


  /**
   * 获取缓存目录下的文件夹路径或文件路径。
   * @param dirPath 文件路径,支持完整路径 和 相对路径（download/wps/doc）。dirPath传空表示根目录
   * @param fileName 文件名（test.text）
   * @returns
   */
  static getCacheDirPath(dirPath: string, fileName?: string): string {
    let filePath = getContext().cacheDir; //根目录
    if (StrHelper.isNotBlank(dirPath)) {
      if (FileUtil.hasDirPath(dirPath)) { //路径中包含根目录，是完整路径。
        filePath = dirPath;
      } else { //路径中不包含根目录，拼接成完整路径。
        filePath = filePath + FileUtil.separator + dirPath;
      }
      if (!FileUtil.accessSync(filePath)) {
        FileUtil.mkdirSync(filePath) //如果文件夹不存在就创建
      }
    }
    if (StrHelper.isNotBlank(fileName)) {
      filePath = filePath + FileUtil.separator + fileName;
    }
    return filePath;
  }


  /**
   * 获取临时目录下的文件夹路径或文件路径。
   * @param dirPath 文件路径,支持完整路径 和 相对路径（download/wps/doc）。dirPath传空表示根目录
   * @param fileName 文件名（test.text）
   * @returns
   */
  static getTempDirPath(dirPath: string, fileName?: string): string {
    let filePath = getContext().tempDir; //根目录
    if (StrHelper.isNotBlank(dirPath)) {
      if (FileUtil.hasDirPath(dirPath)) { //路径中包含根目录，是完整路径。
        filePath = dirPath;
      } else { //路径中不包含根目录，拼接成完整路径。
        filePath = filePath + FileUtil.separator + dirPath;
      }
      if (!FileUtil.accessSync(filePath)) {
        FileUtil.mkdirSync(filePath) //如果文件夹不存在就创建
      }
    }
    if (StrHelper.isNotBlank(fileName)) {
      filePath = filePath + FileUtil.separator + fileName;
    }
    return filePath;
  }


  /**
   * 判断是否是完整路径
   * @param path 文件路径
   */
  static hasDirPath(path: string): boolean {
    let filesDir = getContext().filesDir; //根目录
    let cacheDir = getContext().cacheDir; //根目录
    let tempDir = getContext().tempDir; //根目录
    return StrHelper.startsWith(path, filesDir) || StrHelper.startsWith(path, cacheDir) ||
    StrHelper.startsWith(path, tempDir);
  }

  /**
   * 根据文件名获取文件后缀
   * @param fileName 例如: test.txt  test.doc
   * @returns
   */
  static getFileExtention(fileName: string) {
    if (StrHelper.isNotBlank(fileName) && fileName.includes(".")) {
      return fileName.substring(fileName.lastIndexOf(".") + 1);
    }
    return '';
  }


  /**
   * 判断文件是否是普通文件。
   * @param file string|number 文件应用沙箱路径path或已打开的文件描述符fd。
   * @returns
   */
  static isFile(file: string | number): boolean {
    return fs.statSync(file).isFile();
  }

  /**
   * 判断文件是否是目录。
   * @param file string|number 文件应用沙箱路径path或已打开的文件描述符fd。
   * @returns
   */
  static isDirectory(file: string | number): boolean {
    return fs.statSync(file).isDirectory();
  }


  /**
   * 重命名文件或文件夹，使用Promise异步回调。
   * @param oldPath string 文件的应用沙箱原路径。
   * @param newPath string 文件的应用沙箱新路径。
   * @returns
   */
  static rename(oldPath: string, newPath: string): Promise<void> {
    return fs.rename(oldPath, newPath);
  }

  /**
   * 重命名文件或文件夹，以同步方法。
   * @param oldPath string 文件的应用沙箱原路径。
   * @param newPath string 文件的应用沙箱新路径。
   * @returns
   */
  static renameSync(oldPath: string, newPath: string) {
    fs.renameSync(oldPath, newPath);
  }


  /**
   * 创建目录，当recursion指定为true，可多层级创建目录，使用Promise异步回调。
   * @param path 目录的应用沙箱路径。
   * @param recursion 是否多层级创建目录。recursion指定为true时，可多层级创建目录。recursion指定为false时，仅可创建单层目录。
   * @returns
   */
  static mkdir(path: string, recursion: boolean = true): Promise<void> {
    if (recursion) {
      return fs.mkdir(path, recursion);
    } else {
      return fs.mkdir(path);
    }
  }

  /**
   * 创建目录以同步方法，当recursion指定为true，可多层级创建目录。
   * @param path 目录的应用沙箱路径。
   * @param recursion 是否多层级创建目录。recursion指定为true时，可多层级创建目录。recursion指定为false时，仅可创建单层目录。
   */
  static mkdirSync(path: string, recursion: boolean = true) {
    if (recursion) {
      fs.mkdirSync(path, recursion);
    } else {
      fs.mkdirSync(path);
    }
  }


  /**
   * 删除整个目录，使用Promise异步回调。
   * @param path 目录的应用沙箱路径。
   * @returns
   */
  static rmdir(path: string): Promise<void> {
    return fs.rmdir(path);
  }

  /**
   * 删除整个目录，以同步方法。
   * @param path 目录的应用沙箱路径。
   */
  static rmdirSync(path: string) {
    return fs.rmdirSync(path);
  }


  /**
   * 删除单个文件，使用Promise异步回调。
   * @param path 文件的应用沙箱路径。
   * @returns
   */
  static unlink(path: string): Promise<void> {
    return fs.unlink(path);
  }

  /**
   * 删除单个文件，以同步方法。
   * @param path 文件的应用沙箱路径。
   * @returns
   */
  static unlinkSync(path: string) {
    fs.unlinkSync(path);
  }


  /**
   * 检查文件是否存在，使用Promise异步回调。
   * @param path 文件应用沙箱路径。
   * @returns
   */
  static access(path: string): Promise<boolean> {
    return fs.access(path);
  }

  /**
   * 检查文件是否存在，以同步方法。
   * @param path 文件应用沙箱路径。
   * @returns
   */
  static accessSync(path: string): boolean {
    return fs.accessSync(path);
  }


  /**
   * 打开文件，支持使用URI打开文件。使用Promise异步回调。
   * @param path string 文件的应用沙箱路径或URI。
   * @param mode number 打开文件的选项，必须指定如下选项中的一个，默认以只读方式打开。
   * @returns
   */
  static open(path: string, mode: number = fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE): Promise<fs.File> {
    return fs.open(path, mode);
  }

  /**
   * 打开文件，支持使用URI打开文件。以同步方法。
   * @param path string 文件的应用沙箱路径或URI。
   * @param mode number 打开文件的选项，必须指定如下选项中的一个，默认以只读方式打开。
   * @returns
   */
  static openSync(path: string, mode: number = fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE): fs.File {
    return fs.openSync(path, mode);
  }


  /**
   * 从文件读取数据，使用Promise异步回调。
   * @param fd number 已打开的文件描述符。
   * @param buffer ArrayBuffer 用于保存读取到的文件数据的缓冲区。
   * @param options 支持如下选项：
   *                 offset，number类型，表示期望读取文件的位置。可选，默认从当前位置开始读。
   *                 length，number类型，表示期望读取数据的长度。可选，默认缓冲区长度。
   * @returns
   */
  static read(fd: number, buffer: ArrayBuffer, options?: ReadOptions): Promise<number> {
    return fs.read(fd, buffer, options)
  }

  /**
   * 从文件读取数据，以同步方法。
   * @param fd number 已打开的文件描述符。
   * @param buffer ArrayBuffer 用于保存读取到的文件数据的缓冲区。
   * @param options 支持如下选项：
   *                 offset，number类型，表示期望读取文件的位置。可选，默认从当前位置开始读。
   *                 length，number类型，表示期望读取数据的长度。可选，默认缓冲区长度。
   * @returns
   */
  static readSync(fd: number, buffer: ArrayBuffer, options?: ReadOptions): number {
    return fs.readSync(fd, buffer, options)
  }

  /**
   * 基于文本方式读取文件（即直接读取文件的文本内容），使用Promise异步回调。
   * @param filePath 文件的应用沙箱路径。
   * @param options 支持如下选项：
   *                 offset，number类型，表示期望读取文件的位置。可选，默认从当前位置开始读取。
   *                 length，number类型，表示期望读取数据的长度。可选，默认文件长度。
   *                 encoding，string类型，当数据是 string 类型时有效，表示数据的编码方式，默认 'utf-8'，仅支持 'utf-8'。
   * @returns
   */
  static readText(filePath: string, options?: ReadTextOptions): Promise<string> {
    return fs.readText(filePath, options);
  }

  /**
   * 基于文本方式读取文件（即直接读取文件的文本内容），以同步方法。
   * @param filePath 文件的应用沙箱路径。
   * @param options 支持如下选项：
   *                 offset，number类型，表示期望读取文件的位置。可选，默认从当前位置开始读取。
   *                 length，number类型，表示期望读取数据的长度。可选，默认文件长度。
   *                 encoding，string类型，当数据是 string 类型时有效，表示数据的编码方式，默认 'utf-8'，仅支持 'utf-8'。
   * @returns
   */
  static readTextSync(filePath: string, options?: ReadTextOptions): string {
    return fs.readTextSync(filePath, options);
  }


  /**
   * 将数据写入文件，使用Promise异步回调。
   * @param fd number 已打开的文件描述符。
   * @param buffer ArrayBuffer|string 待写入文件的数据，可来自缓冲区或字符串。
   * @param options 支持如下选项：
   *                 offset，number类型，表示期望写入文件的位置。可选，默认从当前位置开始写。
   *                 length，number类型，表示期望写入数据的长度。可选，默认缓冲区长度。
   *                 encoding，string类型，当数据是string类型时有效，表示数据的编码方式，默认 'utf-8'。当前仅支持 'utf-8'。
   * @returns
   */
  static write(fd: number, buffer: ArrayBuffer | string, options?: WriteOptions): Promise<number> {
    return fs.write(fd, buffer, options)
  }

  /**
   * 将数据写入文件，以同步方法。
   * @param fd number 已打开的文件描述符。
   * @param buffer ArrayBuffer|string 待写入文件的数据，可来自缓冲区或字符串。
   * @param options 支持如下选项：
   *                 offset，number类型，表示期望写入文件的位置。可选，默认从当前位置开始写。
   *                 length，number类型，表示期望写入数据的长度。可选，默认缓冲区长度。
   *                 encoding，string类型，当数据是string类型时有效，表示数据的编码方式，默认 'utf-8'。当前仅支持 'utf-8'。
   * @returns
   */
  static writeSync(fd: number, buffer: ArrayBuffer | string, options?: WriteOptions): number {
    return fs.writeSync(fd, buffer, options)
  }

  /**
   * 将数据写入文件，并关闭文件。
   * @param path string 文件的应用沙箱路径或URI。
   * @param buffer ArrayBuffer|string 待写入文件的数据，可来自缓冲区或字符串。
   * @param append 是否追加，true-追加，false-不追加（直接覆盖）
   * @returns
   */
  static async writeEasy(path: string, buffer: ArrayBuffer | string, append: boolean = true): Promise<number> {
    try {
      let file = FileUtil.openSync(path, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
      let offset = append ? FileUtil.statSync(file.fd).size : 0
      // let options: WriteOptions = { offset: offset, encoding: 'utf-8' };
      return await FileUtil.write(file.fd, buffer).finally(() => {
        FileUtil.close(file.fd); //关闭文件
      });
    } catch (err) {
      let error = err as BusinessError;
      LogUtil.e(`FileUtil-writeEasy-异常 ~ code`, path, error);
      return -1;
    }
  }


  /**
   * 关闭文件，使用Promise异步回调。
   * @param file 已打开的File对象或已打开的文件描述符fd。
   * @returns
   */
  static close(file: fs.File | number): Promise<void> {
    return fs.close(file);
  }

  /**
   * 关闭文件，以同步方法。
   * @param file 已打开的File对象或已打开的文件描述符fd。
   */
  static closeSync(file: fs.File | number) {
    fs.closeSync(file);
  }


  /**
   * 列出文件夹下所有文件名，支持递归列出所有文件名（包含子目录下），支持文件过滤，使用Promise异步回调。
   * @param path string 文件夹的应用沙箱路径。
   * @param options 文件过滤选项。默认不进行过滤。
   *                  recursion boolean 是否递归子目录下文件名，默认为false。
   *                  listNum number 列出文件名数量。当设置0时，列出所有文件，默认为0。
   *                  filter Filter 文件过滤选项。当前仅支持后缀名匹配、文件名模糊查询、文件大小过滤、最近修改时间过滤。
   * @returns
   */
  static listFile(path: string, options?: ListFileOptions): Promise<string[]> {
    return fs.listFile(path, options);
  }

  /**
   * 列出文件夹下所有文件名，支持递归列出所有文件名（包含子目录下），支持文件过滤，以同步方法。
   * @param path string 文件夹的应用沙箱路径。
   * @param options 文件过滤选项。默认不进行过滤。
   *                  recursion boolean 是否递归子目录下文件名，默认为false。
   *                  listNum number 列出文件名数量。当设置0时，列出所有文件，默认为0。
   *                  filter Filter 文件过滤选项。当前仅支持后缀名匹配、文件名模糊查询、文件大小过滤、最近修改时间过滤。
   * @returns
   */
  static listFileSync(path: string, options?: ListFileOptions): string[] {
    return fs.listFileSync(path, options);
  }


  /**
   * 获取文件详细属性信息，使用Promise异步回调。
   * @param file string|number 文件应用沙箱路径path或已打开的文件描述符fd。
   */
  static stat(file: string | number): Promise<fs.Stat> {
    return fs.stat(file);
  }

  /**
   * 获取文件详细属性信息，以同步方法。
   * @param file string|number 文件应用沙箱路径path或已打开的文件描述符fd。
   * @returns
   */
  static statSync(file: string | number): fs.Stat {
    return fs.statSync(file);
  }

  /**
   * 复制文件，使用Promise异步回调。
   * @param src string|number 待复制文件的路径或待复制文件的文件描述符。
   * @param dest string|number 目标文件路径或目标文件的文件描述符。
   * @param mode number 提供覆盖文件的选项，当前仅支持0，且默认为0。0：完全覆盖目标文件。
   * @returns
   */
  static copyFile(src: string | number, dest: string | number, mode: number = 0): Promise<void> {
    return fs.copyFile(src, dest, mode);
  }

  /**
   * 以同步方法复制文件。
   * @param src string|number 待复制文件的路径或待复制文件的文件描述符。
   * @param dest string|number 目标文件路径或目标文件的文件描述符。
   * @param mode number 提供覆盖文件的选项，当前仅支持0，且默认为0。0：完全覆盖目标文件。
   */
  static copyFileSync(src: string | number, dest: string | number, mode: number = 0) {
    fs.copyFileSync(src, dest, mode);
  }


  /**
   * 截断文件，使用Promise异步回调。
   * @param file string|number 文件的应用沙箱路径或已打开的文件描述符fd。
   * @param len number 文件截断后的长度，以字节为单位。默认为0。
   * @returns
   */
  static truncate(file: string | number, len: number = 0): Promise<void> {
    return fs.truncate(file, len)
  }

  /**
   * 截断文件，以同步方法。
   * @param file string|number 文件的应用沙箱路径或已打开的文件描述符fd。
   * @param len number 文件截断后的长度，以字节为单位。默认为0。
   * @returns
   */
  static truncateSync(file: string | number, len: number = 0) {
    fs.truncateSync(file, len)
  }

  /**
   * 格式化文件大小
   * @param fileSize
   * @returns
   */
  static getFormatFileSize(fileSize: number): string {
    if (fileSize < 1024) {
      return fileSize + "B";
    } else if (fileSize < 1024 * 1024) {
      return (fileSize / 1024).toFixed(1) + "KB";
    } else if (fileSize < 1024 * 1024 * 1024) {
      return (fileSize / (1024 * 1024)).toFixed(1) + "MB";
    } else if (fileSize < 1024 * 1024 * 1024 * 1024) {
      return (fileSize / (1024 * 1024 * 1024)).toFixed(1) + "GB";
    } else {
      return (fileSize / (1024 * 1024 * 1024 * 1024)).toFixed(1) + "TB";
    }
  }


  /**
   * 获取resources/rawfile目录下对应的rawfile文件内容，使用同步形式返回
   * @param path rawfile文件路径
   * @returns
   */
  static getRawFileContentSync(path: string): Uint8Array {
    let resourceManager = getContext().resourceManager;
    return resourceManager.getRawFileContentSync(path);
  }

  /**
   * 获取resources/rawfile目录下对应的rawfile文件内容，使用Promise异步回调
   * @param path
   * @returns
   */
  static getRawFileContent(path: string): Promise<Uint8Array> {
    let resourceManager = getContext().resourceManager;
    return resourceManager.getRawFileContent(path);
  }

  /**
   * 获取resources/rawfile目录下对应的rawfile文件内容，使用同步形式返回
   * @param path rawfile文件路径
   * @returns
   */
  static getRawFileContentStrSync(path: string): string {
    let resourceManager = getContext().resourceManager;
    let uint8Array = resourceManager.getRawFileContentSync(path);
    return StrHelper.unit8ArrayToStr(uint8Array);
  }

  /**
   * 获取resources/rawfile目录下对应的rawfile文件内容，使用Promise异步回调
   * @param path
   * @returns
   */
  static async getRawFileContentStr(path: string): Promise<string> {
    let resourceManager = getContext().resourceManager;
    let uint8Array = await resourceManager.getRawFileContent(path);
    return StrHelper.unit8ArrayToStr(uint8Array);
  }
}
