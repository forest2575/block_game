/*追加機能
  ゲームの邪魔をする機能を持つ障害物2つと、プレイを助けるアイテム２つを追加
  ～障害物～
  ・左の細長い障害物に下、横から当たるとボールの速さが速くなります
  ・右の細長い障害物に下、横から当たるとブロックが一列増えます
  （同時にアイテムの箱も一つ生成されます）
  ～アイテム～
  ・動くアイテム１（最初から出ている方）
  　当たるとバーの長さを長くできます
  　→1回当たるとbox一個分の長さが増えます。最大2個分まで増やせます。
  　(三回以上は当たってもバーの長さは増えません）
  ・動くアイテム2
    →右の障害物に当たってブロック列が増えるとこのアイテムも生まれる
    このアイテムに当たると追加された一列分のブロックを消せます
    ※デフォルトのブロックには適用できない
*/

//
// ブロック崩し (バー操作はマウス式)
//

// ブロック崩し本体
BlockBreak blockBreak;
float ballvy=1;

// セットアップ
void setup() {
  size(400, 500);         // ウインドウ設定
  fill(0, 0, 0);          // 塗りつぶし初期値
  blockBreak = new BlockBreak();
}

// 1フレームごとの描画処理
void draw() {
  background(255, 255, 255);      // 背景の初期化(フラッシュ)
  blockBreak.draw();
}

/**
 * ブロック崩し
 */
class BlockBreak {
  //ブロック数設定
  final int blockNumX = 20;                // x軸方向のブロック数(適当に変えてもOK)
  int blockNumY = 11;                    // y軸方向のブロック数(適当に変えてもOK)
  int blockNumY0=5;
  final int blockNumAll = blockNumX * blockNumY;      // 総ブロック数
  //ブロック関連の初期値や固定値の設定
  final int blockX_init = 0;                          // ブロック位置x軸初期値
  int blockX = 0;                                     // ブロック位置x軸
  int blockY = 35;                                    // ブロック位置y軸
  int obstacleH=30;
  boolean collision=false;
  // 各オブジェクト定義
  Ball ball;                                          // ボール定義
  Bar bar;                                            // バー定義
  Block[][] block;                                    // ブロック配列定義
  Obstacle[] obstacle;                               //障害物定義
  Item[] item;
  // コンストラクタ
  BlockBreak() {
     // ボールの生成
    ball = new Ball(width / 4, height / 3, 2, 5, 10);
    // バーの生成
    bar = new Bar(140, height / 100);
    //障害物の生成
    obstacle=new Obstacle[4];
    obstacle[0]=new Obstacle(width-70, blockY+(height/30)*10, 0, 0, 70, 10, obstacleH);
    obstacle[1]=new Obstacle(0, height*4/7, 0, 0, 70, 10, obstacleH);
    //アイテムの生成
    item=new Item[2];
    item[0]=new Item(0, height*4/7, 3, 1, 20, 20, obstacleH);
    item[1]=new Item(width-20, height*4/7, -5, 1, 20, 20, obstacleH);
    // ブロック配列を生成
    block = new Block[blockNumY][blockNumX];
    // ブロックのサイズを決定
    int blockSizeX = width / blockNumX;
    int blockSizeY = height / 30;
    // ブロック群を生成 [回答欄]
    for (int i=0; i<blockNumY; i++) {
      for (int j=0; j<blockNumX; j++) {
        block[i][j]=new Block(blockX, blockY, blockSizeX, blockSizeY);
        blockX+=blockSizeX;
      }
      blockX=blockX_init;
      blockY+=blockSizeY;
    }
  } 

  /** 1フレームごとの描画処理 */
  void draw() {
    if (ball.getVy()==5||ball.getVy()==-5) {
      background(255,255,255);
    }
    else if(ball.getVy()!=0){
        background(255,100,100);
      }
    if (item[0].getfunction()) {
      bar.setSpeedDown(true);
    } 
    int breakBlockNum = 0;          // 壊れているブロックの数を初期化
    // 全てのブロックの破壊判定と描画 [回答欄]
    // クリアしているかの判定のため、壊れているブロックの数をカウントもしておく
    // ヒント: ブロックが消滅している場合、ブロックの衝突判定も描画も行わない
    for (int i=0; i<blockNumY0; i++) {
      for (int j=0; j<blockNumX; j++) {
        if (block[i][j].isBroken()) {
          breakBlockNum++;
        } else {
          block[i][j].show();
          block[i][j].collision(ball);
        }
      }
    }

    // ブロックが残っているならばボール移動
    if (breakBlockNum < blockNumAll) {
      ball.move();                            // ボールの移動処理
      if (ball.collision() == false) {         // 壁との衝突判定
        fill(0, 0, 0);
        textSize(35);
        textAlign(CENTER, CENTER);
        text("Game Over!!", width / 2, height / 2);
      } else {
        bar.collision(ball);                    // バーとの衝突判定
      }
    } else {  // ブロックがすべて壊れているならば
      textSize(35);
      textAlign(CENTER, CENTER);                // テキストの配置を整える
      text("Clear!!", width / 2, height / 2);   // クリア表示
    }
    fill(0, 0, 0);
    textSize(12);
    textAlign(CENTER, CENTER);
    text("Block:" + (blockNumAll - breakBlockNum), width - 40, height - 25);   // 残りブロック数表示
    
    bar.show(item[0]);            // ボールを打ち返すためのボードを表示
    ball.show();           // ボールの描画
    if (item[1].getfunction()) {
      if (blockNumY0>=6) {
        blockNumY0-=1;
      }
    }
    if (obstacle[0].getfunction()) {
      if (blockNumY0<=10) {
        blockNumY0++;
      }
    }   
    
    //障害物２つの描画
    for (int i=0; i<2; i++) {
      obstacle[i].show();
      obstacle[i].move();
    }
    obstacle[0].collision(ball);
    obstacle[1].collision1(ball);
    item[0].show();
    item[0].move();
    item[0].penetration(ball);
    if (blockNumY0>=6) {
      item[1].show();
      item[1].move();
      item[1].collision(ball);
    }
  }
}

/**
 *    ボール（主にボールの移動）
 */
class Ball {
  int x;                          // ボールのX座標
  int y;                          // ボールのY座標
  int vx;                         // ボールのX軸速度
  float vy;                         // ボールのY軸速度
  int d;                          // ボールの直径
  boolean penetrability;          // ボールのブロック貫通性
  boolean destroy;


  // コンストラクタ
  Ball(int x, int y, int vx, float vy, int d) {
    this.x = x;
    this.y = y;
    this.vx = vx;
    this.vy = vy;
    this.d = d;
    penetrability = false;
    destroy=false;
  }

  // ボールの移動
  void move() {
    x += vx;
    y += vy;
  }

  // 壁との衝突判定
  boolean collision() {
    if (x <= d / 2) {  // 左壁
      x = d / 2;
      vx = -vx;
    }
    if (y <= d / 2) {  // 天井
      y = d / 2;
      vy = -vy;
    }
    if (x >= (width - d / 2)) {  // 右壁
      x = width - d / 2;
      vx = -vx;
    }
    if (y >= (height - d / 2)) {  // 底面(ゲームオーバー)
      vx = 0;
      vy = 0;
      return false;
    }
    return true;
  }

  // ボールの描画
  void show() {
    strokeWeight(1);
    if (penetrability) {
      fill(255, 0, 0);        //　貫通弾の時は赤
    }else if(destroy){
      fill(0,255,0);
    }else {
      fill(0, 0, 0);          //　通常時は黒
    }
    ellipse(x, y, d, d);      // ボールの描画
  }

  // これ以降、SetterとGetter
  int getX() {
    return x;
  }
  void setY(int y) {
    this.y = y;
  }
  int getY() {
    return y;
  }
  void setVx(int vx) {
    this.vx = vx;
  }
  int getVx() {
    return vx;
  }
  void setVy(float vy) {
    this.vy = vy;
  }
  float getVy() {
    return vy;
  }
  int getD() {
    return d;
  }
  void setPenetrability(boolean penetrability) {
    this.penetrability = penetrability;
  }
  boolean getPenetrability() {
    return penetrability;
  }
  void setDestroy(boolean destroy) {
    this.destroy= destroy;
  }
  boolean getDestroy() {
    return destroy;
  }
}

/**
 *    バー
 */
class Bar {
  final int y = height - 50;    // バーの左上のy座標 (底から50で固定)
  int sizeX;                    // バー全体の幅(なるべく5の倍数が良い)
  int sizeY;                    // バーの高さ
  int boxSizeX;                 // 分割した時の箱一つ分の幅(全体の1/5)
  int[] boxX;   // バーの各区切りのx座標(左から0)
  boolean speedDown;      //速さを下げるブロック（青）を生成するかの判定     

  Bar(int sizeX, int sizeY) {
    this.sizeX = sizeX;
    this.sizeY = sizeY;
    boxSizeX = sizeX / 7;
    boxX = new int[8];
    this.speedDown=false;
    
  }

  void collision(Ball ball) {
    if ((ball.getY() >= (y - ball.getD() / 2)) &&
      (ball.getY() <= (y + sizeY - ball.getD() / 2))) {  // ボールのy座標がバーと重なる時
      if ((ball.getX() >= boxX[0]) && (ball.getX() <= boxX[1])) {  // 左黒Boxに衝突
        ball.setVx(-2);
        ball.setY(y - ball.getD() / 2);
        ball.setVy(-ball.getVy());
        ball.setPenetrability(false);    // ボールのブロック貫通性なし
        ball.setDestroy(false);
      } else if ((ball.getX() > boxX[1]) && (ball.getX() <= boxX[2])) {   // 左白Boxに衝突
        ball.setVx(-1);
        ball.setY(y - ball.getD() / 2);
        ball.setVy(-ball.getVy());
        ball.setPenetrability(false);    // ボールのブロック貫通性なし
        ball.setDestroy(false);
      } else if ((ball.getX() > boxX[2]) && (ball.getX() <= boxX[3])) {   // 中心赤Boxに衝突
        ball.setY(y - ball.getD() / 2);
        ball.setVy(-ball.getVy());
        ball.setPenetrability(true);     // ボールのブロック貫通性あり
        ball.setDestroy(false);
      } else if ((ball.getX() > boxX[3]) && (ball.getX() <= boxX[4])) {   // 右白Boxに衝突
        ball.setVx(1);
        ball.setY(y - ball.getD() / 2);
        ball.setVy(-ball.getVy());
        ball.setPenetrability(false);    // ボールのブロック貫通性なし
        ball.setDestroy(true);
      } else if ((ball.getX() > boxX[4]) && (ball.getX() <= boxX[5])) {   // 右黒Boxに衝突
        ball.setVx(2);
        ball.setY(y - ball.getD() / 2);
        ball.setVy(-ball.getVy());
        ball.setPenetrability(false);    // ボールのブロック貫通性なし
        ball.setDestroy(false);
      }
      else if ((ball.getX() > boxX[5]) && (ball.getX() <= boxX[6])) {   // 右青Boxに衝突
        ball.setVx(2);
        ball.setVy(5);       //速さを下げる
        ball.setY(y - ball.getD() / 2);  
        ball.setVy(-ball.getVy());
        ball.setPenetrability(false);    // ボールのブロック貫通性なし
        ball.setDestroy(false);   
      }
      else if ((ball.getX() > boxX[7]) && (ball.getX() <= boxX[0])) {   // 左赤Boxに衝突
        ball.setY(y - ball.getD() / 2);
        ball.setVy(-ball.getVy());
        ball.setPenetrability(true);     // ボールのブロック貫通性あり
        ball.setDestroy(false);
     }
    }
  }

  // バー表示メソッド
  void show(Item item) {
    boxX[0] = mouseX - 5 * (boxSizeX / 2);            // 左黒Boxの左上頂点のx座標
    boxX[1] = mouseX - 3 * (boxSizeX / 2);     // 左白Boxの左上頂点のx座標
    boxX[2] = mouseX - boxSizeX / 2;           // 中央赤Boxの左上頂点のx座標
    boxX[3] = mouseX + boxSizeX / 2;           // 右緑Boxの左上頂点のx座標
    boxX[4] = mouseX + 3 * (boxSizeX /2);      // 右黒Boxの左上頂点のx座標
    boxX[5] = mouseX + 5 * (boxSizeX /2);            // 左青Boxの"右上"頂点のx座標
    boxX[6] = mouseX +this.sizeX / 2;            // 左青Boxの"右上"頂点のx座標
    boxX[7] = mouseX -this.sizeX / 2;            // 右赤Boxの"右上"頂点のx座標
    // バーの描画
    fill(0, 0, 0);
    rect(boxX[0], y, boxSizeX, sizeY);        // 左黒Box
    fill(255, 255, 255);
    rect(boxX[1], y, boxSizeX, sizeY);        // 左白Box
    fill(255, 0, 0);
    rect(boxX[2], y, boxSizeX, sizeY);        // 中央赤Box
    fill(0,255,0);
    rect(boxX[3], y, boxSizeX, sizeY);        // 右白緑Box
    fill(0, 0, 0);
    rect(boxX[4], y, boxSizeX, sizeY);        // 右黒Box
    if(speedDown){
    fill(0, 0, 255);
    rect(boxX[5], y, boxSizeX, sizeY);        // 右青Box
    }
    if(item.getcount()>5){
       fill(255, 0, 0);
    rect(boxX[7], y, boxSizeX, sizeY);        // 左青Box
    }
    strokeWeight(1);
  }

  int getX(int i) {
    return boxX[i];
  }
  int getY() {
    return y;
  }
  int getSizeX() {
    return sizeX;
  }
  int getSizeY() {
    return sizeY;
  }
  void setSpeedDown(boolean speedDown) {
    this.speedDown= speedDown;
  }
  boolean getSpeedDown() {
    return speedDown;
  }
  
}

/**
 *    ブロック（ボールとブロックの衝突判定など）
 */
class Block {
  int x;                       // 左上頂点のx座標
  int y;                       // 左上頂点のy座標
  int sizeX;                   // ブロックの幅
  int sizeY;                   // ブロックの高さ
  int count;
  int r;                     //赤の割合
  boolean broken;              // ブロックが破壊されているか否か

  // コンストラクタ
  Block(int x, int y, int sizeX, int sizeY) {
    this.x = x;
    this.y = y;
    this.sizeX = sizeX;
    this.sizeY = sizeY;
    count=0;
    broken = false;
  }

  // ブロックの描画メソッド
  void show() {
    fill(r, 0, 255);       // ブロックの色は青
    rect(x, y, sizeX, sizeY);
    strokeWeight(1);
  }

  // ボールとブロックとの衝突と破壊判定
  // 今回,ボールの衝突判定はボールの中心座標のみで行っている
  void collision(Ball ball) {
    // ボールが貫通弾でないなら、衝突した際にボールの進行方向を変える(速度を変える)
    if (!ball.getPenetrability()) {
      // ブロック左側に当たった場合
      if ((ball.getX() >= x) && (ball.getX() <= (x + 5)) && (ball.getY() >= y) && (ball.getY() <= (y + sizeY))) {
        ball.setVx(-1 * ball.getVx());
      }
      // ブロック右側に当たった場合
      if ((ball.getX() >= (x + sizeX - 5)) && (ball.getX() <= (x + sizeX)) && (ball.getY() >= y) && (ball.getY() <= (y+sizeY))) {
        ball.setVx(-1 * ball.getVx());
      }
      // ブロック上側に当たった場合
      if ((ball.getX() >= x) && (ball.getX() <= (x + sizeX)) && (ball.getY() >= y) && (ball.getY() <= (y + 5))) {
        ball.setVy(-1 * ball.getVy());
      }
      // ブロック下側に当たった場合
      if ((ball.getX() >= x) && (ball.getX() <= (x + sizeX)) && (ball.getY() >= (y + sizeY - 5)) && (ball.getY() <= (y + sizeY))) {
        ball.setVy(-1 * ball.getVy());
      }
    }
    if ((ball.getX() >= x) && (ball.getX() <= (x + sizeX)) && (ball.getY() >= y) && (ball.getY() <= (y + sizeY))) {
      // ブロックに当たった回数のカウント
      if(ball.getDestroy()){
        broken =true;
      }
      else{
      count++;
      if (count==1) {
        r=130;    //回数ごとの色の変更
      }
      if (count==2) {
        r=255;     //回数ごとの色の変更
      }
      if (count==3) {
        broken = true;      //3回目の破壊判定
      }
      }
      // 衝突による破壊判定
      if (ball.getPenetrability()) {
        broken = true;
      }
    }
  }
  boolean isBroken() {
    return broken;
  }
}

/**
 *   障害物
 */
class Obstacle {
  float x;                       // 左上頂点のx座標
  float y;                       // 左上頂点のy座標
  float vx;
  float vy;
  float dvy;
  int d1;
  int d2;
  float h;
  boolean function;
  boolean function1;

  Obstacle(float x, float y, float vx, float vy, int d1, int d2, float h) {
    this.x=x;
    this.y=y;
    this.vx=vx;
    this.vy=vy;
    this.dvy=1.4;
    this.d1=d1;
    this.d2=d2;
    this.h=h;
    function=false;
    function1=false;
  }

  //障害物の移動
  void move() {
    x+=vx;
    y+=vy;
    if (x<0) {
      vx*=-1;
      x=d1/2;
    } else if (x>width-d1/2) {
      vx*=-1;
      x=width-d1/2;
    }
    if (y>height*2/3) {
      vy*=-1;
      y=height*2/3;
    } else if (y<height/3) {
      vy*=-1;
      y=height/3;
    }
  }

  //障害物の描画メソッド
  void show() {
    fill(h+20, h, h+30);
    rect(x, y, d1, d2);
    strokeWeight(0);
  }
  //ボールと障害物との衝突判定
  void collision(Ball ball) {
    // ボールが貫通弾でないなら、衝突した際にボールの進行方向を変える(速度を変える)
    if (!ball.getPenetrability()) {
      // ブロック上側に当たった場合
      if ((ball.getX() >= x) && (ball.getX() <= (x + d1)) && (ball.getY() >= y-ball.getD()/2) && (ball.getY() <= (y + 4))) {
        ball.setVy(-1 * ball.getVy());
        function=false;
      }
      // ブロック左側に当たった場合
      if ((ball.getX()>= x) && (ball.getX() <= (x + 5)) && (ball.getY() >= y) && (ball.getY() <= (y + d2))) {
        ball.setVx(-1 * ball.getVx());
        function=true;
      }
      // ブロック下側に当たった場合
      else if ((ball.getX() >= x) && (ball.getX() <= (x + d1)) && (ball.getY() >= (y + d2 - 4)) && (ball.getY()<= (y + d2+ball.getD()/2))) {
        function=true;
        ball.setVy(-1 * ball.getVy());
      } else {
        function = false;
      }
    }
  }
  void collision1(Ball ball) {
    // ボールが貫通弾でないなら、衝突した際にボールの進行方向を変える(速度を変える)
    if (!ball.getPenetrability()) {
      // ブロック上側に当たった場合
      if ((ball.getX() >= x) && (ball.getX() <= (x + d1)) && (ball.getY() >= y-ball.getD()/2) && (ball.getY() <= (y + 4))) {
        ball.setVy(-1 * ball.getVy());
      }
      // ブロック右側に当たった場合
      if((ball.getX()>= (x + d1 - 5)) && (ball.getX() -ball.getD()/2<= (x + d1)) && (ball.getY() >= y) && (ball.getY() <= y+d2-ball.getD()/2)) {
        ball.setVx(-1 * ball.getVx());
      }
      // ブロック左側に当たった場合
      if ((ball.getX()>= x) && (ball.getX() <= (x + 5)) && (ball.getY() >= y) && (ball.getY() <= (y + d2))) {
        ball.setVx(-1 * ball.getVx());
      }
      // ブロック下側に当たった場合
      else if ((ball.getX()- ball.getD()/2>= x) && (ball.getX()<= (x + d1)) && (ball.getY() >= (y + d2 - 4)) && (ball.getY()<= (y + d2+ball.getD()/2))) {
        ball.setVy(-dvy* ball.getVy());
        function1=true;
      } 
      if (function1){
        dvy=1;
      }
    }
  }

boolean getfunction() {
  return function;
}
boolean getfunction1() {
  return function1;
}

}

/**
 *   アイテム
 */
class Item {
  float x;                       // 左上頂点のx座標
  float y;                       // 左上頂点のy座標
  float vx;
  float vy;
  int d1;
  int d2;
  float h;
  int count;
  boolean function;

  Item(float x, float y, float vx, float vy, int d1, int d2, float h) {
    this.x=x;
    this.y=y;
    this.vx=vx;
    this.vy=vy;
    this.d1=d1;
    this.d2=d2;
    this.h=h;
    function=false;
    count =0;
  }
  //アイテムの移動
  void move() {
    x+=vx;
    y+=vy;
    if (x<0) {
      vx*=-1;
      x=d1/2;
    } else if (x>width-d1/2) {
      vx*=-1;
      x=width-d1/2;
    }
    if (y>height*2/3) {
      vy*=-1;
      y=height*2/3;
    } else if (y<height/3) {
      vy*=-1;
      y=height/3;
    }
  }

  //アイテムの描画メソッド
  void show() {
    fill(h+20, h, h+30);
    rect(x, y, d1, d2);
    strokeWeight(0);
  }
  void collision(Ball ball) {
    // ブロック上側に当たった場合
    if ((ball.getX() >= x) && (ball.getX() <= (x + d1)) && (ball.getY() >= y-ball.getD()/2) && (ball.getY() <= (y + 4))) {
      ball.setVy(-1 * ball.getVy());
      function=true;
    }
     // ブロック右側に当たった場合
      if((ball.getX() >= (x + d1 - 5)) && (ball.getX() <= (x + d1)) && (ball.getY() >= y) && (ball.getY() <= y+d2-ball.getD()/2)) {
        ball.setVx(-1 * ball.getVx());
      }
    // ブロック左側に当たった場合
    if ((ball.getX()>= x) && (ball.getX() <= (x + 5)) && (ball.getY() >= y) && (ball.getY() <= (y + d2))) {
      ball.setVx(-1 * ball.getVx());
      function=true;
    }
    // ブロック下側に当たった場合
    else if ((ball.getX() >= x) && (ball.getX() <= (x + d1)) && (ball.getY() >= (y + d2 - 4)) && (ball.getY()<= (y + d2))) {
      function=true;
      ball.setVy(-1 * ball.getVy());
    } else {
      function = false;
    }
  }
   void penetration(Ball ball) {
      if ((ball.getX() >= x) && (ball.getX() <= (x + d1)) && (ball.getY() >= y) && (ball.getY() <= (y + d2))) {
        function=true;
        count++;
      } else {
        function = false;
      }
      
    }
    boolean getfunction() {
        return function;
    }
    int getcount() {
        return count;
    }
  }

  
