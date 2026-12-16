package Box2D.Collision
{
   import Box2D.Common.Math.b2Math;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.b2Settings;
   
   public class b2BroadPhase
   {
      
      public static var s_validate:Boolean = false;
      
      public static const b2_invalid:uint = b2Settings.USHRT_MAX;
      
      public static const b2_nullEdge:uint = b2Settings.USHRT_MAX;
      
      public var m_pairManager:b2PairManager;
      
      public var m_proxyPool:Array;
      
      public var m_freeProxy:uint;
      
      public var m_bounds:Array;
      
      public var m_queryResults:Array;
      
      public var m_queryResultCount:int;
      
      public var m_worldAABB:b2AABB;
      
      public var m_quantizationFactor:b2Vec2;
      
      public var m_proxyCount:int;
      
      public var m_timeStamp:uint;
      
      public function b2BroadPhase(param1:b2AABB, param2:b2PairCallback)
      {
         var _loc3_:int = 0;
         var _loc4_:Number = NaN;
         var _loc5_:b2Proxy = null;
         var _loc6_:int = 0;
         this.m_pairManager = new b2PairManager();
         this.m_proxyPool = new Array(b2Settings.b2_maxPairs);
         this.m_bounds = new Array(2 * b2Settings.b2_maxProxies);
         this.m_queryResults = new Array(b2Settings.b2_maxProxies);
         this.m_quantizationFactor = new b2Vec2();
         super();
         this.m_pairManager.Initialize(this,param2);
         this.m_worldAABB = param1;
         this.m_proxyCount = 0;
         _loc3_ = 0;
         while(_loc3_ < b2Settings.b2_maxProxies)
         {
            this.m_queryResults[_loc3_] = 0;
            _loc3_++;
         }
         this.m_bounds = new Array(2);
         _loc3_ = 0;
         while(_loc3_ < 2)
         {
            this.m_bounds[_loc3_] = new Array(2 * b2Settings.b2_maxProxies);
            _loc6_ = 0;
            while(_loc6_ < 2 * b2Settings.b2_maxProxies)
            {
               this.m_bounds[_loc3_][_loc6_] = new b2Bound();
               _loc6_++;
            }
            _loc3_++;
         }
         var _loc7_:Number = param1.upperBound.x - param1.lowerBound.x;
         _loc4_ = param1.upperBound.y - param1.lowerBound.y;
         this.m_quantizationFactor.x = b2Settings.USHRT_MAX / _loc7_;
         this.m_quantizationFactor.y = b2Settings.USHRT_MAX / _loc4_;
         _loc3_ = 0;
         while(_loc3_ < b2Settings.b2_maxProxies - 1)
         {
            _loc5_ = new b2Proxy();
            this.m_proxyPool[_loc3_] = _loc5_;
            _loc5_.SetNext(_loc3_ + 1);
            _loc5_.timeStamp = 0;
            _loc5_.overlapCount = b2_invalid;
            _loc5_.userData = null;
            _loc3_++;
         }
         _loc5_ = new b2Proxy();
         this.m_proxyPool[int(b2Settings.b2_maxProxies - 1)] = _loc5_;
         _loc5_.SetNext(b2Pair.b2_nullProxy);
         _loc5_.timeStamp = 0;
         _loc5_.overlapCount = b2_invalid;
         _loc5_.userData = null;
         this.m_freeProxy = 0;
         this.m_timeStamp = 1;
         this.m_queryResultCount = 0;
      }
      
      public static function BinarySearch(param1:Array, param2:int, param3:uint) : uint
      {
         var _loc4_:int = 0;
         var _loc5_:b2Bound = null;
         var _loc6_:int = 0;
         var _loc7_:int = param2 - 1;
         while(_loc6_ <= _loc7_)
         {
            _loc4_ = (_loc6_ + _loc7_) / 2;
            _loc5_ = param1[_loc4_];
            if(_loc5_.value > param3)
            {
               _loc7_ = _loc4_ - 1;
            }
            else
            {
               if(_loc5_.value >= param3)
               {
                  return uint(_loc4_);
               }
               _loc6_ = _loc4_ + 1;
            }
         }
         return uint(_loc6_);
      }
      
      public function InRange(param1:b2AABB) : Boolean
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         _loc2_ = param1.lowerBound.x;
         _loc3_ = param1.lowerBound.y;
         _loc2_ -= this.m_worldAABB.upperBound.x;
         _loc3_ -= this.m_worldAABB.upperBound.y;
         _loc4_ = this.m_worldAABB.lowerBound.x;
         _loc5_ = this.m_worldAABB.lowerBound.y;
         _loc4_ -= param1.upperBound.x;
         _loc5_ -= param1.upperBound.y;
         _loc2_ = b2Math.b2Max(_loc2_,_loc4_);
         _loc3_ = b2Math.b2Max(_loc3_,_loc5_);
         return b2Math.b2Max(_loc2_,_loc3_) < 0;
      }
      
      public function GetProxy(param1:int) : b2Proxy
      {
         var _loc2_:b2Proxy = this.m_proxyPool[param1];
         if(param1 == b2Pair.b2_nullProxy || _loc2_.IsValid() == false)
         {
            return null;
         }
         return _loc2_;
      }
      
      public function CreateProxy(param1:b2AABB, param2:*) : uint
      {
         var _loc3_:uint = 0;
         var _loc4_:b2Proxy = null;
         var _loc5_:Array = null;
         var _loc6_:uint = 0;
         var _loc7_:uint = 0;
         var _loc8_:Array = null;
         var _loc9_:Array = null;
         var _loc10_:Array = null;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:b2Bound = null;
         var _loc14_:b2Bound = null;
         var _loc15_:b2Bound = null;
         var _loc16_:int = 0;
         var _loc17_:b2Proxy = null;
         var _loc18_:uint = this.m_freeProxy;
         _loc4_ = this.m_proxyPool[_loc18_];
         this.m_freeProxy = _loc4_.GetNext();
         _loc4_.overlapCount = 0;
         _loc4_.userData = param2;
         var _loc19_:uint = 2 * this.m_proxyCount;
         var _loc20_:Array = new Array();
         var _loc21_:Array = new Array();
         this.ComputeBounds(_loc20_,_loc21_,param1);
         var _loc22_:int = 0;
         while(_loc22_ < 2)
         {
            _loc5_ = this.m_bounds[_loc22_];
            _loc8_ = [_loc6_];
            _loc9_ = [_loc7_];
            this.Query(_loc8_,_loc9_,_loc20_[_loc22_],_loc21_[_loc22_],_loc5_,_loc19_,_loc22_);
            _loc6_ = uint(_loc8_[0]);
            _loc7_ = uint(_loc9_[0]);
            _loc10_ = new Array();
            _loc12_ = _loc19_ - _loc7_;
            _loc11_ = 0;
            while(_loc11_ < _loc12_)
            {
               _loc10_[_loc11_] = new b2Bound();
               _loc13_ = _loc10_[_loc11_];
               _loc14_ = _loc5_[int(_loc7_ + _loc11_)];
               _loc13_.value = _loc14_.value;
               _loc13_.proxyId = _loc14_.proxyId;
               _loc13_.stabbingCount = _loc14_.stabbingCount;
               _loc11_++;
            }
            _loc12_ = int(_loc10_.length);
            _loc16_ = _loc7_ + 2;
            _loc11_ = 0;
            while(_loc11_ < _loc12_)
            {
               _loc14_ = _loc10_[_loc11_];
               _loc13_ = _loc5_[int(_loc16_ + _loc11_)];
               _loc13_.value = _loc14_.value;
               _loc13_.proxyId = _loc14_.proxyId;
               _loc13_.stabbingCount = _loc14_.stabbingCount;
               _loc11_++;
            }
            _loc10_ = new Array();
            _loc12_ = _loc7_ - _loc6_;
            _loc11_ = 0;
            while(_loc11_ < _loc12_)
            {
               _loc10_[_loc11_] = new b2Bound();
               _loc13_ = _loc10_[_loc11_];
               _loc14_ = _loc5_[int(_loc6_ + _loc11_)];
               _loc13_.value = _loc14_.value;
               _loc13_.proxyId = _loc14_.proxyId;
               _loc13_.stabbingCount = _loc14_.stabbingCount;
               _loc11_++;
            }
            _loc12_ = int(_loc10_.length);
            _loc16_ = _loc6_ + 1;
            _loc11_ = 0;
            while(_loc11_ < _loc12_)
            {
               _loc14_ = _loc10_[_loc11_];
               _loc13_ = _loc5_[int(_loc16_ + _loc11_)];
               _loc13_.value = _loc14_.value;
               _loc13_.proxyId = _loc14_.proxyId;
               _loc13_.stabbingCount = _loc14_.stabbingCount;
               _loc11_++;
            }
            _loc7_++;
            _loc13_ = _loc5_[_loc6_];
            _loc14_ = _loc5_[_loc7_];
            _loc13_.value = _loc20_[_loc22_];
            _loc13_.proxyId = _loc18_;
            _loc14_.value = _loc21_[_loc22_];
            _loc14_.proxyId = _loc18_;
            _loc15_ = _loc5_[int(_loc6_ - 1)];
            _loc13_.stabbingCount = _loc6_ == 0 ? uint(0) : uint(_loc15_.stabbingCount);
            _loc15_ = _loc5_[int(_loc7_ - 1)];
            _loc14_.stabbingCount = _loc15_.stabbingCount;
            _loc3_ = _loc6_;
            while(_loc3_ < _loc7_)
            {
               _loc15_ = _loc5_[_loc3_];
               ++_loc15_.stabbingCount;
               _loc3_++;
            }
            _loc3_ = _loc6_;
            while(_loc3_ < _loc19_ + 2)
            {
               _loc13_ = _loc5_[_loc3_];
               _loc17_ = this.m_proxyPool[_loc13_.proxyId];
               if(_loc13_.IsLower())
               {
                  _loc17_.lowerBounds[_loc22_] = _loc3_;
               }
               else
               {
                  _loc17_.upperBounds[_loc22_] = _loc3_;
               }
               _loc3_++;
            }
            _loc22_++;
         }
         ++this.m_proxyCount;
         var _loc23_:int = 0;
         while(_loc23_ < this.m_queryResultCount)
         {
            this.m_pairManager.AddBufferedPair(_loc18_,this.m_queryResults[_loc23_]);
            _loc23_++;
         }
         this.m_pairManager.Commit();
         this.m_queryResultCount = 0;
         this.IncrementTimeStamp();
         return _loc18_;
      }
      
      public function DestroyProxy(param1:uint) : void
      {
         var _loc2_:b2Bound = null;
         var _loc3_:b2Bound = null;
         var _loc4_:Array = null;
         var _loc5_:uint = 0;
         var _loc6_:uint = 0;
         var _loc7_:uint = 0;
         var _loc8_:uint = 0;
         var _loc9_:Array = null;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:uint = 0;
         var _loc14_:int = 0;
         var _loc15_:b2Proxy = null;
         var _loc16_:b2Proxy = this.m_proxyPool[param1];
         var _loc17_:int = 2 * this.m_proxyCount;
         var _loc18_:int = 0;
         while(_loc18_ < 2)
         {
            _loc4_ = this.m_bounds[_loc18_];
            _loc5_ = uint(_loc16_.lowerBounds[_loc18_]);
            _loc6_ = uint(_loc16_.upperBounds[_loc18_]);
            _loc2_ = _loc4_[_loc5_];
            _loc7_ = _loc2_.value;
            _loc3_ = _loc4_[_loc6_];
            _loc8_ = _loc3_.value;
            _loc9_ = new Array();
            _loc11_ = _loc6_ - _loc5_ - 1;
            _loc10_ = 0;
            while(_loc10_ < _loc11_)
            {
               _loc9_[_loc10_] = new b2Bound();
               _loc2_ = _loc9_[_loc10_];
               _loc3_ = _loc4_[int(_loc5_ + 1 + _loc10_)];
               _loc2_.value = _loc3_.value;
               _loc2_.proxyId = _loc3_.proxyId;
               _loc2_.stabbingCount = _loc3_.stabbingCount;
               _loc10_++;
            }
            _loc11_ = int(_loc9_.length);
            _loc12_ = int(_loc5_);
            _loc10_ = 0;
            while(_loc10_ < _loc11_)
            {
               _loc3_ = _loc9_[_loc10_];
               _loc2_ = _loc4_[int(_loc12_ + _loc10_)];
               _loc2_.value = _loc3_.value;
               _loc2_.proxyId = _loc3_.proxyId;
               _loc2_.stabbingCount = _loc3_.stabbingCount;
               _loc10_++;
            }
            _loc9_ = new Array();
            _loc11_ = _loc17_ - _loc6_ - 1;
            _loc10_ = 0;
            while(_loc10_ < _loc11_)
            {
               _loc9_[_loc10_] = new b2Bound();
               _loc2_ = _loc9_[_loc10_];
               _loc3_ = _loc4_[int(_loc6_ + 1 + _loc10_)];
               _loc2_.value = _loc3_.value;
               _loc2_.proxyId = _loc3_.proxyId;
               _loc2_.stabbingCount = _loc3_.stabbingCount;
               _loc10_++;
            }
            _loc11_ = int(_loc9_.length);
            _loc12_ = _loc6_ - 1;
            _loc10_ = 0;
            while(_loc10_ < _loc11_)
            {
               _loc3_ = _loc9_[_loc10_];
               _loc2_ = _loc4_[int(_loc12_ + _loc10_)];
               _loc2_.value = _loc3_.value;
               _loc2_.proxyId = _loc3_.proxyId;
               _loc2_.stabbingCount = _loc3_.stabbingCount;
               _loc10_++;
            }
            _loc11_ = _loc17_ - 2;
            _loc13_ = _loc5_;
            while(_loc13_ < _loc11_)
            {
               _loc2_ = _loc4_[_loc13_];
               _loc15_ = this.m_proxyPool[_loc2_.proxyId];
               if(_loc2_.IsLower())
               {
                  _loc15_.lowerBounds[_loc18_] = _loc13_;
               }
               else
               {
                  _loc15_.upperBounds[_loc18_] = _loc13_;
               }
               _loc13_++;
            }
            _loc11_ = _loc6_ - 1;
            _loc14_ = int(_loc5_);
            while(_loc14_ < _loc11_)
            {
               _loc2_ = _loc4_[_loc14_];
               --_loc2_.stabbingCount;
               _loc14_++;
            }
            this.Query([0],[0],_loc7_,_loc8_,_loc4_,_loc17_ - 2,_loc18_);
            _loc18_++;
         }
         var _loc19_:int = 0;
         while(_loc19_ < this.m_queryResultCount)
         {
            this.m_pairManager.RemoveBufferedPair(param1,this.m_queryResults[_loc19_]);
            _loc19_++;
         }
         this.m_pairManager.Commit();
         this.m_queryResultCount = 0;
         this.IncrementTimeStamp();
         _loc16_.userData = null;
         _loc16_.overlapCount = b2_invalid;
         _loc16_.lowerBounds[0] = b2_invalid;
         _loc16_.lowerBounds[1] = b2_invalid;
         _loc16_.upperBounds[0] = b2_invalid;
         _loc16_.upperBounds[1] = b2_invalid;
         _loc16_.SetNext(this.m_freeProxy);
         this.m_freeProxy = param1;
         --this.m_proxyCount;
      }
      
      public function MoveProxy(param1:uint, param2:b2AABB) : void
      {
         var _loc3_:Array = null;
         var _loc4_:* = 0;
         var _loc5_:uint = 0;
         var _loc6_:uint = 0;
         var _loc7_:b2Bound = null;
         var _loc8_:b2Bound = null;
         var _loc9_:b2Bound = null;
         var _loc10_:uint = 0;
         var _loc11_:b2Proxy = null;
         var _loc12_:Array = null;
         var _loc13_:uint = 0;
         var _loc14_:uint = 0;
         var _loc15_:uint = 0;
         var _loc16_:uint = 0;
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         var _loc19_:uint = 0;
         var _loc20_:b2Proxy = null;
         if(param1 == b2Pair.b2_nullProxy || b2Settings.b2_maxProxies <= param1)
         {
            return;
         }
         if(param2.IsValid() == false)
         {
            return;
         }
         var _loc21_:uint = 2 * this.m_proxyCount;
         var _loc22_:b2Proxy = this.m_proxyPool[param1];
         var _loc23_:b2BoundValues = new b2BoundValues();
         this.ComputeBounds(_loc23_.lowerValues,_loc23_.upperValues,param2);
         var _loc24_:b2BoundValues = new b2BoundValues();
         _loc5_ = 0;
         while(_loc5_ < 2)
         {
            _loc7_ = this.m_bounds[_loc5_][_loc22_.lowerBounds[_loc5_]];
            _loc24_.lowerValues[_loc5_] = _loc7_.value;
            _loc7_ = this.m_bounds[_loc5_][_loc22_.upperBounds[_loc5_]];
            _loc24_.upperValues[_loc5_] = _loc7_.value;
            _loc5_++;
         }
         _loc5_ = 0;
         while(_loc5_ < 2)
         {
            _loc12_ = this.m_bounds[_loc5_];
            _loc13_ = uint(_loc22_.lowerBounds[_loc5_]);
            _loc14_ = uint(_loc22_.upperBounds[_loc5_]);
            _loc15_ = uint(_loc23_.lowerValues[_loc5_]);
            _loc16_ = uint(_loc23_.upperValues[_loc5_]);
            _loc7_ = _loc12_[_loc13_];
            _loc17_ = _loc15_ - _loc7_.value;
            _loc7_.value = _loc15_;
            _loc7_ = _loc12_[_loc14_];
            _loc18_ = _loc16_ - _loc7_.value;
            _loc7_.value = _loc16_;
            if(_loc17_ < 0)
            {
               _loc6_ = _loc13_;
               while(_loc6_ > 0 && _loc15_ < (_loc12_[int(_loc6_ - 1)] as b2Bound).value)
               {
                  _loc7_ = _loc12_[_loc6_];
                  _loc8_ = _loc12_[int(_loc6_ - 1)];
                  _loc19_ = _loc8_.proxyId;
                  _loc20_ = this.m_proxyPool[_loc8_.proxyId];
                  ++_loc8_.stabbingCount;
                  if(_loc8_.IsUpper() == true)
                  {
                     if(this.TestOverlap(_loc23_,_loc20_))
                     {
                        this.m_pairManager.AddBufferedPair(param1,_loc19_);
                     }
                     _loc3_ = _loc20_.upperBounds;
                     _loc4_ = int(_loc3_[_loc5_]);
                     _loc4_ = _loc4_ + 1;
                     _loc3_[_loc5_] = _loc4_;
                     ++_loc7_.stabbingCount;
                  }
                  else
                  {
                     _loc3_ = _loc20_.lowerBounds;
                     _loc4_ = int(_loc3_[_loc5_]);
                     _loc4_ = _loc4_ + 1;
                     _loc3_[_loc5_] = _loc4_;
                     --_loc7_.stabbingCount;
                  }
                  _loc3_ = _loc22_.lowerBounds;
                  _loc4_ = int(_loc3_[_loc5_]);
                  _loc4_ = _loc4_ - 1;
                  _loc3_[_loc5_] = _loc4_;
                  _loc7_.Swap(_loc8_);
                  _loc6_--;
               }
            }
            if(_loc18_ > 0)
            {
               _loc6_ = _loc14_;
               while(_loc6_ < _loc21_ - 1 && (_loc12_[int(_loc6_ + 1)] as b2Bound).value <= _loc16_)
               {
                  _loc7_ = _loc12_[_loc6_];
                  _loc9_ = _loc12_[int(_loc6_ + 1)];
                  _loc10_ = _loc9_.proxyId;
                  _loc11_ = this.m_proxyPool[_loc10_];
                  ++_loc9_.stabbingCount;
                  if(_loc9_.IsLower() == true)
                  {
                     if(this.TestOverlap(_loc23_,_loc11_))
                     {
                        this.m_pairManager.AddBufferedPair(param1,_loc10_);
                     }
                     _loc3_ = _loc11_.lowerBounds;
                     _loc4_ = int(_loc3_[_loc5_]);
                     _loc4_ = _loc4_ - 1;
                     _loc3_[_loc5_] = _loc4_;
                     ++_loc7_.stabbingCount;
                  }
                  else
                  {
                     _loc3_ = _loc11_.upperBounds;
                     _loc4_ = int(_loc3_[_loc5_]);
                     _loc4_ = _loc4_ - 1;
                     _loc3_[_loc5_] = _loc4_;
                     --_loc7_.stabbingCount;
                  }
                  _loc3_ = _loc22_.upperBounds;
                  _loc4_ = int(_loc3_[_loc5_]);
                  _loc4_ = _loc4_ + 1;
                  _loc3_[_loc5_] = _loc4_;
                  _loc7_.Swap(_loc9_);
                  _loc6_++;
               }
            }
            if(_loc17_ > 0)
            {
               _loc6_ = _loc13_;
               while(_loc6_ < _loc21_ - 1 && (_loc12_[int(_loc6_ + 1)] as b2Bound).value <= _loc15_)
               {
                  _loc7_ = _loc12_[_loc6_];
                  _loc9_ = _loc12_[int(_loc6_ + 1)];
                  _loc10_ = _loc9_.proxyId;
                  _loc11_ = this.m_proxyPool[_loc10_];
                  --_loc9_.stabbingCount;
                  if(_loc9_.IsUpper())
                  {
                     if(this.TestOverlap(_loc24_,_loc11_))
                     {
                        this.m_pairManager.RemoveBufferedPair(param1,_loc10_);
                     }
                     _loc3_ = _loc11_.upperBounds;
                     _loc4_ = int(_loc3_[_loc5_]);
                     _loc4_ = _loc4_ - 1;
                     _loc3_[_loc5_] = _loc4_;
                     --_loc7_.stabbingCount;
                  }
                  else
                  {
                     _loc3_ = _loc11_.lowerBounds;
                     _loc4_ = int(_loc3_[_loc5_]);
                     _loc4_ = _loc4_ - 1;
                     _loc3_[_loc5_] = _loc4_;
                     ++_loc7_.stabbingCount;
                  }
                  _loc3_ = _loc22_.lowerBounds;
                  _loc4_ = int(_loc3_[_loc5_]);
                  _loc4_ = _loc4_ + 1;
                  _loc3_[_loc5_] = _loc4_;
                  _loc7_.Swap(_loc9_);
                  _loc6_++;
               }
            }
            if(_loc18_ < 0)
            {
               _loc6_ = _loc14_;
               while(_loc6_ > 0 && _loc16_ < (_loc12_[int(_loc6_ - 1)] as b2Bound).value)
               {
                  _loc7_ = _loc12_[_loc6_];
                  _loc8_ = _loc12_[int(_loc6_ - 1)];
                  _loc19_ = _loc8_.proxyId;
                  _loc20_ = this.m_proxyPool[_loc19_];
                  --_loc8_.stabbingCount;
                  if(_loc8_.IsLower() == true)
                  {
                     if(this.TestOverlap(_loc24_,_loc20_))
                     {
                        this.m_pairManager.RemoveBufferedPair(param1,_loc19_);
                     }
                     _loc3_ = _loc20_.lowerBounds;
                     _loc4_ = int(_loc3_[_loc5_]);
                     _loc4_ = _loc4_ + 1;
                     _loc3_[_loc5_] = _loc4_;
                     --_loc7_.stabbingCount;
                  }
                  else
                  {
                     _loc3_ = _loc20_.upperBounds;
                     _loc4_ = int(_loc3_[_loc5_]);
                     _loc4_ = _loc4_ + 1;
                     _loc3_[_loc5_] = _loc4_;
                     ++_loc7_.stabbingCount;
                  }
                  _loc3_ = _loc22_.upperBounds;
                  _loc4_ = int(_loc3_[_loc5_]);
                  _loc4_ = _loc4_ - 1;
                  _loc3_[_loc5_] = _loc4_;
                  _loc7_.Swap(_loc8_);
                  _loc6_--;
               }
            }
            _loc5_++;
         }
      }
      
      public function Commit() : void
      {
         this.m_pairManager.Commit();
      }
      
      public function QueryAABB(param1:b2AABB, param2:*, param3:int) : int
      {
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:b2Proxy = null;
         var _loc7_:Array = new Array();
         var _loc8_:Array = new Array();
         this.ComputeBounds(_loc7_,_loc8_,param1);
         var _loc9_:Array = [_loc4_];
         var _loc10_:Array = [_loc5_];
         this.Query(_loc9_,_loc10_,_loc7_[0],_loc8_[0],this.m_bounds[0],2 * this.m_proxyCount,0);
         this.Query(_loc9_,_loc10_,_loc7_[1],_loc8_[1],this.m_bounds[1],2 * this.m_proxyCount,1);
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         while(_loc12_ < this.m_queryResultCount && _loc11_ < param3)
         {
            _loc6_ = this.m_proxyPool[this.m_queryResults[_loc12_]];
            param2[_loc12_] = _loc6_.userData;
            _loc12_++;
            _loc11_++;
         }
         this.m_queryResultCount = 0;
         this.IncrementTimeStamp();
         return _loc11_;
      }
      
      public function Validate() : void
      {
         var _loc1_:b2Pair = null;
         var _loc2_:b2Proxy = null;
         var _loc3_:b2Proxy = null;
         var _loc4_:Boolean = false;
         var _loc5_:b2Bound = null;
         var _loc6_:uint = 0;
         var _loc7_:uint = 0;
         var _loc8_:uint = 0;
         var _loc9_:b2Bound = null;
         var _loc10_:int = 0;
         while(_loc10_ < 2)
         {
            _loc5_ = this.m_bounds[_loc10_];
            _loc6_ = 2 * this.m_proxyCount;
            _loc7_ = 0;
            _loc8_ = 0;
            while(_loc8_ < _loc6_)
            {
               _loc9_ = _loc5_[_loc8_];
               if(_loc9_.IsLower() == true)
               {
                  _loc7_++;
               }
               else
               {
                  _loc7_--;
               }
               _loc8_++;
            }
            _loc10_++;
         }
      }
      
      private function ComputeBounds(param1:Array, param2:Array, param3:b2AABB) : void
      {
         var _loc4_:Number = param3.lowerBound.x;
         var _loc5_:Number = param3.lowerBound.y;
         _loc4_ = b2Math.b2Min(_loc4_,this.m_worldAABB.upperBound.x);
         _loc5_ = b2Math.b2Min(_loc5_,this.m_worldAABB.upperBound.y);
         _loc4_ = b2Math.b2Max(_loc4_,this.m_worldAABB.lowerBound.x);
         _loc5_ = b2Math.b2Max(_loc5_,this.m_worldAABB.lowerBound.y);
         var _loc6_:Number = param3.upperBound.x;
         var _loc7_:Number = param3.upperBound.y;
         _loc6_ = b2Math.b2Min(_loc6_,this.m_worldAABB.upperBound.x);
         _loc7_ = b2Math.b2Min(_loc7_,this.m_worldAABB.upperBound.y);
         _loc6_ = b2Math.b2Max(_loc6_,this.m_worldAABB.lowerBound.x);
         _loc7_ = b2Math.b2Max(_loc7_,this.m_worldAABB.lowerBound.y);
         param1[0] = uint(this.m_quantizationFactor.x * (_loc4_ - this.m_worldAABB.lowerBound.x)) & b2Settings.USHRT_MAX - 1;
         param2[0] = uint(this.m_quantizationFactor.x * (_loc6_ - this.m_worldAABB.lowerBound.x)) & 0xFFFF | 1;
         param1[1] = uint(this.m_quantizationFactor.y * (_loc5_ - this.m_worldAABB.lowerBound.y)) & b2Settings.USHRT_MAX - 1;
         param2[1] = uint(this.m_quantizationFactor.y * (_loc7_ - this.m_worldAABB.lowerBound.y)) & 0xFFFF | 1;
      }
      
      private function TestOverlapValidate(param1:b2Proxy, param2:b2Proxy) : Boolean
      {
         var _loc3_:Array = null;
         var _loc4_:b2Bound = null;
         var _loc5_:b2Bound = null;
         var _loc6_:int = 0;
         while(_loc6_ < 2)
         {
            _loc3_ = this.m_bounds[_loc6_];
            _loc4_ = _loc3_[param1.lowerBounds[_loc6_]];
            _loc5_ = _loc3_[param2.upperBounds[_loc6_]];
            if(_loc4_.value > _loc5_.value)
            {
               return false;
            }
            _loc4_ = _loc3_[param1.upperBounds[_loc6_]];
            _loc5_ = _loc3_[param2.lowerBounds[_loc6_]];
            if(_loc4_.value < _loc5_.value)
            {
               return false;
            }
            _loc6_++;
         }
         return true;
      }
      
      public function TestOverlap(param1:b2BoundValues, param2:b2Proxy) : Boolean
      {
         var _loc3_:Array = null;
         var _loc4_:b2Bound = null;
         var _loc5_:int = 0;
         while(_loc5_ < 2)
         {
            _loc3_ = this.m_bounds[_loc5_];
            _loc4_ = _loc3_[param2.upperBounds[_loc5_]];
            if(param1.lowerValues[_loc5_] > _loc4_.value)
            {
               return false;
            }
            _loc4_ = _loc3_[param2.lowerBounds[_loc5_]];
            if(param1.upperValues[_loc5_] < _loc4_.value)
            {
               return false;
            }
            _loc5_++;
         }
         return true;
      }
      
      private function Query(param1:Array, param2:Array, param3:uint, param4:uint, param5:Array, param6:uint, param7:int) : void
      {
         var _loc8_:b2Bound = null;
         var _loc9_:* = 0;
         var _loc10_:* = 0;
         var _loc11_:b2Proxy = null;
         var _loc12_:uint = BinarySearch(param5,param6,param3);
         var _loc13_:uint = BinarySearch(param5,param6,param4);
         var _loc14_:uint = _loc12_;
         while(_loc14_ < _loc13_)
         {
            _loc8_ = param5[_loc14_];
            if(_loc8_.IsLower())
            {
               this.IncrementOverlapCount(_loc8_.proxyId);
            }
            _loc14_++;
         }
         if(_loc12_ > 0)
         {
            _loc9_ = int(_loc12_ - 1);
            _loc8_ = param5[_loc9_];
            _loc10_ = int(_loc8_.stabbingCount);
            while(_loc10_)
            {
               _loc8_ = param5[_loc9_];
               if(_loc8_.IsLower())
               {
                  _loc11_ = this.m_proxyPool[_loc8_.proxyId];
                  if(_loc12_ <= _loc11_.upperBounds[param7])
                  {
                     this.IncrementOverlapCount(_loc8_.proxyId);
                     _loc10_--;
                  }
               }
               _loc9_--;
            }
         }
         param1[0] = _loc12_;
         param2[0] = _loc13_;
      }
      
      private function IncrementOverlapCount(param1:uint) : void
      {
         var _loc2_:b2Proxy = this.m_proxyPool[param1];
         if(_loc2_.timeStamp < this.m_timeStamp)
         {
            _loc2_.timeStamp = this.m_timeStamp;
            _loc2_.overlapCount = 1;
         }
         else
         {
            _loc2_.overlapCount = 2;
            this.m_queryResults[this.m_queryResultCount] = param1;
            ++this.m_queryResultCount;
         }
      }
      
      private function IncrementTimeStamp() : void
      {
         var _loc1_:uint = 0;
         if(this.m_timeStamp == b2Settings.USHRT_MAX)
         {
            _loc1_ = 0;
            while(_loc1_ < b2Settings.b2_maxProxies)
            {
               (this.m_proxyPool[_loc1_] as b2Proxy).timeStamp = 0;
               _loc1_++;
            }
            this.m_timeStamp = 1;
         }
         else
         {
            ++this.m_timeStamp;
         }
      }
   }
}

