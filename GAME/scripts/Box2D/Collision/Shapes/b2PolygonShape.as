package Box2D.Collision.Shapes
{
   import Box2D.Collision.b2AABB;
   import Box2D.Collision.b2OBB;
   import Box2D.Collision.b2Segment;
   import Box2D.Common.Math.b2Mat22;
   import Box2D.Common.Math.b2Math;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.Math.b2XForm;
   import Box2D.Common.b2Settings;
   
   public class b2PolygonShape extends b2Shape
   {
      
      private static var s_computeMat:b2Mat22 = new b2Mat22();
      
      private static var s_sweptAABB1:b2AABB = new b2AABB();
      
      private static var s_sweptAABB2:b2AABB = new b2AABB();
      
      private var s_supportVec:b2Vec2;
      
      public var m_centroid:b2Vec2;
      
      public var m_obb:b2OBB;
      
      public var m_vertices:Array;
      
      public var m_normals:Array;
      
      public var m_coreVertices:Array;
      
      public var m_vertexCount:int;
      
      public function b2PolygonShape(param1:b2ShapeDef)
      {
         var _loc2_:int = 0;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         this.s_supportVec = new b2Vec2();
         this.m_obb = new b2OBB();
         this.m_vertices = new Array(b2Settings.b2_maxPolygonVertices);
         this.m_normals = new Array(b2Settings.b2_maxPolygonVertices);
         this.m_coreVertices = new Array(b2Settings.b2_maxPolygonVertices);
         super(param1);
         m_type = e_polygonShape;
         var _loc15_:b2PolygonDef = param1 as b2PolygonDef;
         this.m_vertexCount = _loc15_.vertexCount;
         var _loc16_:int = _loc2_;
         var _loc17_:int = _loc2_;
         _loc2_ = 0;
         while(_loc2_ < this.m_vertexCount)
         {
            this.m_vertices[_loc2_] = _loc15_.vertices[_loc2_].Copy();
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.m_vertexCount)
         {
            _loc16_ = _loc2_;
            _loc17_ = _loc2_ + 1 < this.m_vertexCount ? int(_loc2_ + 1) : 0;
            _loc3_ = this.m_vertices[_loc17_].x - this.m_vertices[_loc16_].x;
            _loc4_ = this.m_vertices[_loc17_].y - this.m_vertices[_loc16_].y;
            _loc5_ = Math.sqrt(_loc3_ * _loc3_ + _loc4_ * _loc4_);
            this.m_normals[_loc2_] = new b2Vec2(_loc4_ / _loc5_,-_loc3_ / _loc5_);
            _loc2_++;
         }
         this.m_centroid = ComputeCentroid(_loc15_.vertices,_loc15_.vertexCount);
         ComputeOBB(this.m_obb,this.m_vertices,this.m_vertexCount);
         _loc2_ = 0;
         while(_loc2_ < this.m_vertexCount)
         {
            _loc16_ = _loc2_ - 1 >= 0 ? int(_loc2_ - 1) : int(this.m_vertexCount - 1);
            _loc17_ = _loc2_;
            _loc6_ = Number(this.m_normals[_loc16_].x);
            _loc7_ = Number(this.m_normals[_loc16_].y);
            _loc8_ = Number(this.m_normals[_loc17_].x);
            _loc9_ = Number(this.m_normals[_loc17_].y);
            _loc10_ = this.m_vertices[_loc2_].x - this.m_centroid.x;
            _loc11_ = this.m_vertices[_loc2_].y - this.m_centroid.y;
            _loc12_ = _loc6_ * _loc10_ + _loc7_ * _loc11_ - b2Settings.b2_toiSlop;
            _loc13_ = _loc8_ * _loc10_ + _loc9_ * _loc11_ - b2Settings.b2_toiSlop;
            _loc14_ = 1 / (_loc6_ * _loc9_ - _loc7_ * _loc8_);
            this.m_coreVertices[_loc2_] = new b2Vec2(_loc14_ * (_loc9_ * _loc12_ - _loc7_ * _loc13_) + this.m_centroid.x,_loc14_ * (_loc6_ * _loc13_ - _loc8_ * _loc12_) + this.m_centroid.y);
            _loc2_++;
         }
      }
      
      public static function ComputeCentroid(param1:Array, param2:int) : b2Vec2
      {
         var _loc3_:b2Vec2 = null;
         var _loc5_:b2Vec2 = null;
         var _loc12_:Number = NaN;
         _loc3_ = null;
         var _loc4_:Number = NaN;
         _loc5_ = null;
         var _loc6_:b2Vec2 = null;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         _loc12_ = NaN;
         _loc3_ = new b2Vec2();
         var _loc13_:Number = 0;
         var _loc14_:Number = 0;
         var _loc15_:Number = 0;
         _loc4_ = 1 / 3;
         var _loc16_:int = 0;
         while(_loc16_ < param2)
         {
            _loc5_ = param1[_loc16_];
            _loc6_ = _loc16_ + 1 < param2 ? param1[int(_loc16_ + 1)] : param1[0];
            _loc7_ = _loc5_.x - _loc14_;
            _loc8_ = _loc5_.y - _loc15_;
            _loc9_ = _loc6_.x - _loc14_;
            _loc10_ = _loc6_.y - _loc15_;
            _loc11_ = _loc7_ * _loc10_ - _loc8_ * _loc9_;
            _loc12_ = 0.5 * _loc11_;
            _loc13_ += _loc12_;
            _loc3_.x += _loc12_ * _loc4_ * (_loc14_ + _loc5_.x + _loc6_.x);
            _loc3_.y += _loc12_ * _loc4_ * (_loc15_ + _loc5_.y + _loc6_.y);
            _loc16_++;
         }
         _loc3_.x *= 1 / _loc13_;
         _loc3_.y *= 1 / _loc13_;
         return _loc3_;
      }
      
      public static function ComputeOBB(param1:b2OBB, param2:Array, param3:int) : void
      {
         var _loc4_:int = 0;
         var _loc5_:b2Vec2 = null;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:int = 0;
         var _loc16_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc18_:Number = NaN;
         var _loc19_:Number = NaN;
         var _loc20_:Number = NaN;
         var _loc21_:Number = NaN;
         var _loc22_:Number = NaN;
         var _loc23_:b2Mat22 = null;
         var _loc24_:Array = new Array(b2Settings.b2_maxPolygonVertices + 1);
         _loc4_ = 0;
         while(_loc4_ < param3)
         {
            _loc24_[_loc4_] = param2[_loc4_];
            _loc4_++;
         }
         _loc24_[param3] = _loc24_[0];
         var _loc25_:Number = Number.MAX_VALUE;
         _loc4_ = 1;
         while(_loc4_ <= param3)
         {
            _loc5_ = _loc24_[int(_loc4_ - 1)];
            _loc6_ = _loc24_[_loc4_].x - _loc5_.x;
            _loc7_ = _loc24_[_loc4_].y - _loc5_.y;
            _loc8_ = Math.sqrt(_loc6_ * _loc6_ + _loc7_ * _loc7_);
            _loc6_ /= _loc8_;
            _loc7_ /= _loc8_;
            _loc9_ = -_loc7_;
            _loc10_ = _loc6_;
            _loc11_ = Number.MAX_VALUE;
            _loc12_ = Number.MAX_VALUE;
            _loc13_ = -Number.MAX_VALUE;
            _loc14_ = -Number.MAX_VALUE;
            _loc15_ = 0;
            while(_loc15_ < param3)
            {
               _loc17_ = _loc24_[_loc15_].x - _loc5_.x;
               _loc18_ = _loc24_[_loc15_].y - _loc5_.y;
               _loc19_ = _loc6_ * _loc17_ + _loc7_ * _loc18_;
               _loc20_ = _loc9_ * _loc17_ + _loc10_ * _loc18_;
               if(_loc19_ < _loc11_)
               {
                  _loc11_ = _loc19_;
               }
               if(_loc20_ < _loc12_)
               {
                  _loc12_ = _loc20_;
               }
               if(_loc19_ > _loc13_)
               {
                  _loc13_ = _loc19_;
               }
               if(_loc20_ > _loc14_)
               {
                  _loc14_ = _loc20_;
               }
               _loc15_++;
            }
            _loc16_ = (_loc13_ - _loc11_) * (_loc14_ - _loc12_);
            if(_loc16_ < 0.95 * _loc25_)
            {
               _loc25_ = _loc16_;
               param1.R.col1.x = _loc6_;
               param1.R.col1.y = _loc7_;
               param1.R.col2.x = _loc9_;
               param1.R.col2.y = _loc10_;
               _loc21_ = 0.5 * (_loc11_ + _loc13_);
               _loc22_ = 0.5 * (_loc12_ + _loc14_);
               _loc23_ = param1.R;
               param1.center.x = _loc5_.x + (_loc23_.col1.x * _loc21_ + _loc23_.col2.x * _loc22_);
               param1.center.y = _loc5_.y + (_loc23_.col1.y * _loc21_ + _loc23_.col2.y * _loc22_);
               param1.extents.x = 0.5 * (_loc13_ - _loc11_);
               param1.extents.y = 0.5 * (_loc14_ - _loc12_);
            }
            _loc4_++;
         }
      }
      
      override public function TestPoint(param1:b2XForm, param2:b2Vec2) : Boolean
      {
         var _loc3_:b2Vec2 = null;
         var _loc4_:Number = NaN;
         var _loc5_:b2Mat22 = param1.R;
         var _loc6_:Number = param2.x - param1.position.x;
         var _loc7_:Number = param2.y - param1.position.y;
         var _loc8_:Number = _loc6_ * _loc5_.col1.x + _loc7_ * _loc5_.col1.y;
         var _loc9_:Number = _loc6_ * _loc5_.col2.x + _loc7_ * _loc5_.col2.y;
         var _loc10_:int = 0;
         while(_loc10_ < this.m_vertexCount)
         {
            _loc3_ = this.m_vertices[_loc10_];
            _loc6_ = _loc8_ - _loc3_.x;
            _loc7_ = _loc9_ - _loc3_.y;
            _loc3_ = this.m_normals[_loc10_];
            _loc4_ = _loc3_.x * _loc6_ + _loc3_.y * _loc7_;
            if(_loc4_ > 0)
            {
               return false;
            }
            _loc10_++;
         }
         return true;
      }
      
      override public function TestSegment(param1:b2XForm, param2:Array, param3:b2Vec2, param4:b2Segment, param5:Number) : Boolean
      {
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:b2Mat22 = null;
         var _loc9_:b2Vec2 = null;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = 0;
         var _loc13_:Number = param5;
         _loc6_ = param4.p1.x - param1.position.x;
         _loc7_ = param4.p1.y - param1.position.y;
         _loc8_ = param1.R;
         var _loc14_:Number = _loc6_ * _loc8_.col1.x + _loc7_ * _loc8_.col1.y;
         var _loc15_:Number = _loc6_ * _loc8_.col2.x + _loc7_ * _loc8_.col2.y;
         _loc6_ = param4.p2.x - param1.position.x;
         _loc7_ = param4.p2.y - param1.position.y;
         _loc8_ = param1.R;
         var _loc16_:Number = _loc6_ * _loc8_.col1.x + _loc7_ * _loc8_.col1.y;
         var _loc17_:Number = _loc6_ * _loc8_.col2.x + _loc7_ * _loc8_.col2.y;
         var _loc18_:Number = _loc16_ - _loc14_;
         var _loc19_:Number = _loc17_ - _loc15_;
         var _loc20_:int = -1;
         var _loc21_:int = 0;
         while(_loc21_ < this.m_vertexCount)
         {
            _loc9_ = this.m_vertices[_loc21_];
            _loc6_ = _loc9_.x - _loc14_;
            _loc7_ = _loc9_.y - _loc15_;
            _loc9_ = this.m_normals[_loc21_];
            _loc10_ = _loc9_.x * _loc6_ + _loc9_.y * _loc7_;
            _loc11_ = _loc9_.x * _loc18_ + _loc9_.y * _loc19_;
            if(_loc11_ < 0 && _loc10_ < _loc12_ * _loc11_)
            {
               _loc12_ = _loc10_ / _loc11_;
               _loc20_ = _loc21_;
            }
            else if(_loc11_ > 0 && _loc10_ < _loc13_ * _loc11_)
            {
               _loc13_ = _loc10_ / _loc11_;
            }
            if(_loc13_ < _loc12_)
            {
               return false;
            }
            _loc21_++;
         }
         if(_loc20_ >= 0)
         {
            param2[0] = _loc12_;
            _loc8_ = param1.R;
            _loc9_ = this.m_normals[_loc20_];
            param3.x = _loc8_.col1.x * _loc9_.x + _loc8_.col2.x * _loc9_.y;
            param3.y = _loc8_.col1.y * _loc9_.x + _loc8_.col2.y * _loc9_.y;
            return true;
         }
         return false;
      }
      
      override public function ComputeAABB(param1:b2AABB, param2:b2XForm) : void
      {
         var _loc3_:b2Mat22 = null;
         var _loc4_:b2Vec2 = null;
         var _loc5_:b2Mat22 = s_computeMat;
         _loc3_ = param2.R;
         _loc4_ = this.m_obb.R.col1;
         _loc5_.col1.x = _loc3_.col1.x * _loc4_.x + _loc3_.col2.x * _loc4_.y;
         _loc5_.col1.y = _loc3_.col1.y * _loc4_.x + _loc3_.col2.y * _loc4_.y;
         _loc4_ = this.m_obb.R.col2;
         _loc5_.col2.x = _loc3_.col1.x * _loc4_.x + _loc3_.col2.x * _loc4_.y;
         _loc5_.col2.y = _loc3_.col1.y * _loc4_.x + _loc3_.col2.y * _loc4_.y;
         _loc5_.Abs();
         var _loc6_:b2Mat22 = _loc5_;
         _loc4_ = this.m_obb.extents;
         var _loc7_:Number = _loc6_.col1.x * _loc4_.x + _loc6_.col2.x * _loc4_.y;
         var _loc8_:Number = _loc6_.col1.y * _loc4_.x + _loc6_.col2.y * _loc4_.y;
         _loc3_ = param2.R;
         _loc4_ = this.m_obb.center;
         var _loc9_:Number = param2.position.x + (_loc3_.col1.x * _loc4_.x + _loc3_.col2.x * _loc4_.y);
         var _loc10_:Number = param2.position.y + (_loc3_.col1.y * _loc4_.x + _loc3_.col2.y * _loc4_.y);
         param1.lowerBound.Set(_loc9_ - _loc7_,_loc10_ - _loc8_);
         param1.upperBound.Set(_loc9_ + _loc7_,_loc10_ + _loc8_);
      }
      
      override public function ComputeSweptAABB(param1:b2AABB, param2:b2XForm, param3:b2XForm) : void
      {
         var _loc4_:b2AABB = s_sweptAABB1;
         var _loc5_:b2AABB = s_sweptAABB2;
         this.ComputeAABB(_loc4_,param2);
         this.ComputeAABB(_loc5_,param3);
         param1.lowerBound.Set(_loc4_.lowerBound.x < _loc5_.lowerBound.x ? Number(_loc4_.lowerBound.x) : Number(_loc5_.lowerBound.x),_loc4_.lowerBound.y < _loc5_.lowerBound.y ? Number(_loc4_.lowerBound.y) : Number(_loc5_.lowerBound.y));
         param1.upperBound.Set(_loc4_.upperBound.x > _loc5_.upperBound.x ? Number(_loc4_.upperBound.x) : Number(_loc5_.upperBound.x),_loc4_.upperBound.y > _loc5_.upperBound.y ? Number(_loc4_.upperBound.y) : Number(_loc5_.upperBound.y));
      }
      
      override public function ComputeMass(param1:b2MassData) : void
      {
         var _loc2_:b2Vec2 = null;
         var _loc3_:b2Vec2 = null;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc18_:Number = 0;
         var _loc19_:Number = 0;
         var _loc20_:Number = 0;
         var _loc21_:Number = 0;
         var _loc22_:Number = 0;
         var _loc23_:Number = 0;
         var _loc24_:Number = 1 / 3;
         var _loc25_:int = 0;
         while(_loc25_ < this.m_vertexCount)
         {
            _loc2_ = this.m_vertices[_loc25_];
            _loc3_ = _loc25_ + 1 < this.m_vertexCount ? this.m_vertices[int(_loc25_ + 1)] : this.m_vertices[0];
            _loc4_ = _loc2_.x - _loc22_;
            _loc5_ = _loc2_.y - _loc23_;
            _loc6_ = _loc3_.x - _loc22_;
            _loc7_ = _loc3_.y - _loc23_;
            _loc8_ = _loc4_ * _loc7_ - _loc5_ * _loc6_;
            _loc9_ = 0.5 * _loc8_;
            _loc20_ += _loc9_;
            _loc18_ += _loc9_ * _loc24_ * (_loc22_ + _loc2_.x + _loc3_.x);
            _loc19_ += _loc9_ * _loc24_ * (_loc23_ + _loc2_.y + _loc3_.y);
            _loc10_ = _loc22_;
            _loc11_ = _loc23_;
            _loc12_ = _loc4_;
            _loc13_ = _loc5_;
            _loc14_ = _loc6_;
            _loc15_ = _loc7_;
            _loc16_ = _loc24_ * (0.25 * (_loc12_ * _loc12_ + _loc14_ * _loc12_ + _loc14_ * _loc14_) + (_loc10_ * _loc12_ + _loc10_ * _loc14_)) + 0.5 * _loc10_ * _loc10_;
            _loc17_ = _loc24_ * (0.25 * (_loc13_ * _loc13_ + _loc15_ * _loc13_ + _loc15_ * _loc15_) + (_loc11_ * _loc13_ + _loc11_ * _loc15_)) + 0.5 * _loc11_ * _loc11_;
            _loc21_ += _loc8_ * (_loc16_ + _loc17_);
            _loc25_++;
         }
         param1.mass = m_density * _loc20_;
         _loc18_ *= 1 / _loc20_;
         _loc19_ *= 1 / _loc20_;
         param1.center.Set(_loc18_,_loc19_);
         param1.I = m_density * _loc21_;
      }
      
      public function GetOBB() : b2OBB
      {
         return this.m_obb;
      }
      
      public function GetCentroid() : b2Vec2
      {
         return this.m_centroid;
      }
      
      public function GetVertexCount() : int
      {
         return this.m_vertexCount;
      }
      
      public function GetVertices() : Array
      {
         return this.m_vertices;
      }
      
      public function GetCoreVertices() : Array
      {
         return this.m_coreVertices;
      }
      
      public function GetNormals() : Array
      {
         return this.m_normals;
      }
      
      public function GetFirstVertex(param1:b2XForm) : b2Vec2
      {
         return b2Math.b2MulX(param1,this.m_coreVertices[0]);
      }
      
      public function Centroid(param1:b2XForm) : b2Vec2
      {
         return b2Math.b2MulX(param1,this.m_centroid);
      }
      
      public function Support(param1:b2XForm, param2:Number, param3:Number) : b2Vec2
      {
         var _loc4_:b2Vec2 = null;
         var _loc5_:b2Mat22 = null;
         var _loc6_:Number = NaN;
         _loc5_ = param1.R;
         var _loc7_:Number = param2 * _loc5_.col1.x + param3 * _loc5_.col1.y;
         var _loc8_:Number = param2 * _loc5_.col2.x + param3 * _loc5_.col2.y;
         var _loc9_:int = 0;
         _loc4_ = this.m_coreVertices[0];
         var _loc10_:Number = _loc4_.x * _loc7_ + _loc4_.y * _loc8_;
         var _loc11_:int = 1;
         while(_loc11_ < this.m_vertexCount)
         {
            _loc4_ = this.m_coreVertices[_loc11_];
            _loc6_ = _loc4_.x * _loc7_ + _loc4_.y * _loc8_;
            if(_loc6_ > _loc10_)
            {
               _loc9_ = _loc11_;
               _loc10_ = _loc6_;
            }
            _loc11_++;
         }
         _loc5_ = param1.R;
         _loc4_ = this.m_coreVertices[_loc9_];
         this.s_supportVec.x = param1.position.x + (_loc5_.col1.x * _loc4_.x + _loc5_.col2.x * _loc4_.y);
         this.s_supportVec.y = param1.position.y + (_loc5_.col1.y * _loc4_.x + _loc5_.col2.y * _loc4_.y);
         return this.s_supportVec;
      }
      
      override public function UpdateSweepRadius(param1:b2Vec2) : void
      {
         var _loc2_:b2Vec2 = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         m_sweepRadius = 0;
         var _loc5_:int = 0;
         while(_loc5_ < this.m_vertexCount)
         {
            _loc2_ = this.m_coreVertices[_loc5_];
            _loc3_ = _loc2_.x - param1.x;
            _loc4_ = _loc2_.y - param1.y;
            _loc3_ = Math.sqrt(_loc3_ * _loc3_ + _loc4_ * _loc4_);
            if(_loc3_ > m_sweepRadius)
            {
               m_sweepRadius = _loc3_;
            }
            _loc5_++;
         }
      }
   }
}

