package Box2D.Dynamics
{
   import Box2D.Collision.Shapes.b2CircleShape;
   import Box2D.Collision.Shapes.b2PolygonShape;
   import Box2D.Collision.Shapes.b2Shape;
   import Box2D.Collision.b2AABB;
   import Box2D.Collision.b2BroadPhase;
   import Box2D.Collision.b2OBB;
   import Box2D.Collision.b2Pair;
   import Box2D.Collision.b2Proxy;
   import Box2D.Collision.b2TimeOfImpact;
   import Box2D.Common.Math.b2Mat22;
   import Box2D.Common.Math.b2Math;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.Math.b2XForm;
   import Box2D.Common.b2Color;
   import Box2D.Common.b2Settings;
   import Box2D.Dynamics.Contacts.b2Contact;
   import Box2D.Dynamics.Contacts.b2ContactEdge;
   import Box2D.Dynamics.Joints.b2Joint;
   import Box2D.Dynamics.Joints.b2JointDef;
   import Box2D.Dynamics.Joints.b2JointEdge;
   import Box2D.Dynamics.Joints.b2PulleyJoint;
   
   public class b2World
   {
      
      public static var m_positionCorrection:Boolean;
      
      public static var m_warmStarting:Boolean;
      
      public static var m_continuousPhysics:Boolean;
      
      private static var s_jointColor:b2Color = new b2Color(0.5,0.8,0.8);
      
      private static var s_coreColor:b2Color = new b2Color(0.9,0.6,0.6);
      
      private static var s_xf:b2XForm = new b2XForm();
      
      public var m_blockAllocator:*;
      
      public var m_stackAllocator:*;
      
      public var m_lock:Boolean;
      
      public var m_broadPhase:b2BroadPhase;
      
      public var m_contactManager:b2ContactManager = new b2ContactManager();
      
      public var m_bodyList:b2Body;
      
      public var m_jointList:b2Joint;
      
      public var m_contactList:b2Contact;
      
      public var m_bodyCount:int;
      
      public var m_contactCount:int;
      
      public var m_jointCount:int;
      
      public var m_gravity:b2Vec2;
      
      public var m_allowSleep:Boolean;
      
      public var m_groundBody:b2Body;
      
      public var m_destructionListener:b2DestructionListener;
      
      public var m_boundaryListener:b2BoundaryListener;
      
      public var m_contactFilter:b2ContactFilter;
      
      public var m_contactListener:b2ContactListener;
      
      public var m_debugDraw:b2DebugDraw;
      
      public var m_inv_dt0:Number;
      
      public var m_positionIterationCount:int;
      
      public function b2World(param1:b2AABB, param2:b2Vec2, param3:Boolean)
      {
         super();
         this.m_destructionListener = null;
         this.m_boundaryListener = null;
         this.m_contactFilter = b2ContactFilter.b2_defaultFilter;
         this.m_contactListener = null;
         this.m_debugDraw = null;
         this.m_bodyList = null;
         this.m_contactList = null;
         this.m_jointList = null;
         this.m_bodyCount = 0;
         this.m_contactCount = 0;
         this.m_jointCount = 0;
         m_positionCorrection = true;
         m_warmStarting = true;
         m_continuousPhysics = true;
         this.m_allowSleep = param3;
         this.m_gravity = param2;
         this.m_lock = false;
         this.m_inv_dt0 = 0;
         this.m_contactManager.m_world = this;
         this.m_broadPhase = new b2BroadPhase(param1,this.m_contactManager);
         var _loc4_:b2BodyDef = new b2BodyDef();
         this.m_groundBody = this.CreateBody(_loc4_);
      }
      
      public function SetDestructionListener(param1:b2DestructionListener) : void
      {
         this.m_destructionListener = param1;
      }
      
      public function SetBoundaryListener(param1:b2BoundaryListener) : void
      {
         this.m_boundaryListener = param1;
      }
      
      public function SetContactFilter(param1:b2ContactFilter) : void
      {
         this.m_contactFilter = param1;
      }
      
      public function SetContactListener(param1:b2ContactListener) : void
      {
         this.m_contactListener = param1;
      }
      
      public function SetDebugDraw(param1:b2DebugDraw) : void
      {
         this.m_debugDraw = param1;
      }
      
      public function Validate() : void
      {
         this.m_broadPhase.Validate();
      }
      
      public function GetProxyCount() : int
      {
         return this.m_broadPhase.m_proxyCount;
      }
      
      public function GetPairCount() : int
      {
         return this.m_broadPhase.m_pairManager.m_pairCount;
      }
      
      public function CreateBody(param1:b2BodyDef) : b2Body
      {
         if(this.m_lock == true)
         {
            return null;
         }
         var _loc2_:b2Body = new b2Body(param1,this);
         _loc2_.m_prev = null;
         _loc2_.m_next = this.m_bodyList;
         if(this.m_bodyList)
         {
            this.m_bodyList.m_prev = _loc2_;
         }
         this.m_bodyList = _loc2_;
         ++this.m_bodyCount;
         return _loc2_;
      }
      
      public function DestroyBody(param1:b2Body) : void
      {
         var _loc2_:b2JointEdge = null;
         var _loc3_:b2Shape = null;
         if(this.m_lock == true)
         {
            return;
         }
         var _loc4_:b2JointEdge = param1.m_jointList;
         while(_loc4_)
         {
            _loc2_ = _loc4_;
            _loc4_ = _loc4_.next;
            if(this.m_destructionListener)
            {
               this.m_destructionListener.SayGoodbyeJoint(_loc2_.joint);
            }
            this.DestroyJoint(_loc2_.joint);
         }
         var _loc5_:b2Shape = param1.m_shapeList;
         while(_loc5_)
         {
            _loc3_ = _loc5_;
            _loc5_ = _loc5_.m_next;
            if(this.m_destructionListener)
            {
               this.m_destructionListener.SayGoodbyeShape(_loc3_);
            }
            _loc3_.DestroyProxy(this.m_broadPhase);
            b2Shape.Destroy(_loc3_,this.m_blockAllocator);
         }
         if(param1.m_prev)
         {
            param1.m_prev.m_next = param1.m_next;
         }
         if(param1.m_next)
         {
            param1.m_next.m_prev = param1.m_prev;
         }
         if(param1 == this.m_bodyList)
         {
            this.m_bodyList = param1.m_next;
         }
         --this.m_bodyCount;
      }
      
      public function CreateJoint(param1:b2JointDef) : b2Joint
      {
         var _loc2_:b2Body = null;
         var _loc3_:b2Shape = null;
         var _loc4_:b2Joint = b2Joint.Create(param1,this.m_blockAllocator);
         _loc4_.m_prev = null;
         _loc4_.m_next = this.m_jointList;
         if(this.m_jointList)
         {
            this.m_jointList.m_prev = _loc4_;
         }
         this.m_jointList = _loc4_;
         ++this.m_jointCount;
         _loc4_.m_node1.joint = _loc4_;
         _loc4_.m_node1.other = _loc4_.m_body2;
         _loc4_.m_node1.prev = null;
         _loc4_.m_node1.next = _loc4_.m_body1.m_jointList;
         if(_loc4_.m_body1.m_jointList)
         {
            _loc4_.m_body1.m_jointList.prev = _loc4_.m_node1;
         }
         _loc4_.m_body1.m_jointList = _loc4_.m_node1;
         _loc4_.m_node2.joint = _loc4_;
         _loc4_.m_node2.other = _loc4_.m_body1;
         _loc4_.m_node2.prev = null;
         _loc4_.m_node2.next = _loc4_.m_body2.m_jointList;
         if(_loc4_.m_body2.m_jointList)
         {
            _loc4_.m_body2.m_jointList.prev = _loc4_.m_node2;
         }
         _loc4_.m_body2.m_jointList = _loc4_.m_node2;
         if(param1.collideConnected == false)
         {
            _loc2_ = param1.body1.m_shapeCount < param1.body2.m_shapeCount ? param1.body1 : param1.body2;
            _loc3_ = _loc2_.m_shapeList;
            while(_loc3_)
            {
               _loc3_.RefilterProxy(this.m_broadPhase,_loc2_.m_xf);
               _loc3_ = _loc3_.m_next;
            }
         }
         return _loc4_;
      }
      
      public function DestroyJoint(param1:b2Joint) : void
      {
         var _loc2_:b2Body = null;
         var _loc3_:b2Shape = null;
         var _loc4_:Boolean = param1.m_collideConnected;
         if(param1.m_prev)
         {
            param1.m_prev.m_next = param1.m_next;
         }
         if(param1.m_next)
         {
            param1.m_next.m_prev = param1.m_prev;
         }
         if(param1 == this.m_jointList)
         {
            this.m_jointList = param1.m_next;
         }
         var _loc5_:b2Body = param1.m_body1;
         var _loc6_:b2Body = param1.m_body2;
         _loc5_.WakeUp();
         _loc6_.WakeUp();
         if(param1.m_node1.prev)
         {
            param1.m_node1.prev.next = param1.m_node1.next;
         }
         if(param1.m_node1.next)
         {
            param1.m_node1.next.prev = param1.m_node1.prev;
         }
         if(param1.m_node1 == _loc5_.m_jointList)
         {
            _loc5_.m_jointList = param1.m_node1.next;
         }
         param1.m_node1.prev = null;
         param1.m_node1.next = null;
         if(param1.m_node2.prev)
         {
            param1.m_node2.prev.next = param1.m_node2.next;
         }
         if(param1.m_node2.next)
         {
            param1.m_node2.next.prev = param1.m_node2.prev;
         }
         if(param1.m_node2 == _loc6_.m_jointList)
         {
            _loc6_.m_jointList = param1.m_node2.next;
         }
         param1.m_node2.prev = null;
         param1.m_node2.next = null;
         b2Joint.Destroy(param1,this.m_blockAllocator);
         --this.m_jointCount;
         if(_loc4_ == false)
         {
            _loc2_ = _loc5_.m_shapeCount < _loc6_.m_shapeCount ? _loc5_ : _loc6_;
            _loc3_ = _loc2_.m_shapeList;
            while(_loc3_)
            {
               _loc3_.RefilterProxy(this.m_broadPhase,_loc2_.m_xf);
               _loc3_ = _loc3_.m_next;
            }
         }
      }
      
      public function Refilter(param1:b2Shape) : void
      {
         param1.RefilterProxy(this.m_broadPhase,param1.m_body.m_xf);
      }
      
      public function SetWarmStarting(param1:Boolean) : void
      {
         m_warmStarting = param1;
      }
      
      public function SetPositionCorrection(param1:Boolean) : void
      {
         m_positionCorrection = param1;
      }
      
      public function SetContinuousPhysics(param1:Boolean) : void
      {
         m_continuousPhysics = param1;
      }
      
      public function GetBodyCount() : int
      {
         return this.m_bodyCount;
      }
      
      public function GetJointCount() : int
      {
         return this.m_jointCount;
      }
      
      public function GetContactCount() : int
      {
         return this.m_contactCount;
      }
      
      public function SetGravity(param1:b2Vec2) : void
      {
         this.m_gravity = param1;
      }
      
      public function GetGroundBody() : b2Body
      {
         return this.m_groundBody;
      }
      
      public function Step(param1:Number, param2:int) : void
      {
         this.m_lock = true;
         var _loc3_:b2TimeStep = new b2TimeStep();
         _loc3_.dt = param1;
         _loc3_.maxIterations = param2;
         if(param1 > 0)
         {
            _loc3_.inv_dt = 1 / param1;
         }
         else
         {
            _loc3_.inv_dt = 0;
         }
         _loc3_.dtRatio = this.m_inv_dt0 * param1;
         _loc3_.positionCorrection = m_positionCorrection;
         _loc3_.warmStarting = m_warmStarting;
         this.m_contactManager.Collide();
         if(_loc3_.dt > 0)
         {
            this.Solve(_loc3_);
         }
         if(m_continuousPhysics && _loc3_.dt > 0)
         {
            this.SolveTOI(_loc3_);
         }
         this.DrawDebugData();
         this.m_inv_dt0 = _loc3_.inv_dt;
         this.m_lock = false;
      }
      
      public function Query(param1:b2AABB, param2:Array, param3:int) : int
      {
         var _loc4_:Array = new Array(param3);
         var _loc5_:int = this.m_broadPhase.QueryAABB(param1,_loc4_,param3);
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_)
         {
            param2[_loc6_] = _loc4_[_loc6_];
            _loc6_++;
         }
         return _loc5_;
      }
      
      public function GetBodyList() : b2Body
      {
         return this.m_bodyList;
      }
      
      public function GetJointList() : b2Joint
      {
         return this.m_jointList;
      }
      
      public function Solve(param1:b2TimeStep) : void
      {
         var _loc2_:b2Body = null;
         var _loc3_:* = 0;
         var _loc4_:int = 0;
         var _loc5_:b2Body = null;
         var _loc6_:b2ContactEdge = null;
         var _loc7_:b2JointEdge = null;
         var _loc8_:Boolean = false;
         this.m_positionIterationCount = 0;
         var _loc9_:b2Island = new b2Island(this.m_bodyCount,this.m_contactCount,this.m_jointCount,this.m_stackAllocator,this.m_contactListener);
         _loc2_ = this.m_bodyList;
         while(_loc2_)
         {
            _loc2_.m_flags &= ~b2Body.e_islandFlag;
            _loc2_ = _loc2_.m_next;
         }
         var _loc10_:b2Contact = this.m_contactList;
         while(_loc10_)
         {
            _loc10_.m_flags &= ~b2Contact.e_islandFlag;
            _loc10_ = _loc10_.m_next;
         }
         var _loc11_:b2Joint = this.m_jointList;
         while(_loc11_)
         {
            _loc11_.m_islandFlag = false;
            _loc11_ = _loc11_.m_next;
         }
         var _loc12_:int = this.m_bodyCount;
         var _loc13_:Array = new Array(_loc12_);
         var _loc14_:b2Body = this.m_bodyList;
         while(_loc14_)
         {
            if(!(_loc14_.m_flags & (b2Body.e_islandFlag | b2Body.e_sleepFlag | b2Body.e_frozenFlag)))
            {
               if(!_loc14_.IsStatic())
               {
                  _loc9_.Clear();
                  _loc3_ = 0;
                  _loc13_[_loc3_] = _loc14_;
                  _loc3_++;
                  _loc14_.m_flags |= b2Body.e_islandFlag;
                  while(_loc3_ > 0)
                  {
                     _loc2_ = _loc13_[--_loc3_];
                     _loc9_.AddBody(_loc2_);
                     _loc2_.m_flags &= ~b2Body.e_sleepFlag;
                     if(!_loc2_.IsStatic())
                     {
                        _loc6_ = _loc2_.m_contactList;
                        while(_loc6_)
                        {
                           if(!(_loc6_.contact.m_flags & (b2Contact.e_islandFlag | b2Contact.e_nonSolidFlag)))
                           {
                              if(_loc6_.contact.m_manifoldCount != 0)
                              {
                                 _loc9_.AddContact(_loc6_.contact);
                                 _loc6_.contact.m_flags |= b2Contact.e_islandFlag;
                                 _loc5_ = _loc6_.other;
                                 if(!(_loc5_.m_flags & b2Body.e_islandFlag))
                                 {
                                    var _loc15_:Number;
                                    _loc13_[_loc15_ = _loc3_++] = _loc5_;
                                    _loc5_.m_flags |= b2Body.e_islandFlag;
                                 }
                              }
                           }
                           _loc6_ = _loc6_.next;
                        }
                        _loc7_ = _loc2_.m_jointList;
                        while(_loc7_)
                        {
                           if(_loc7_.joint.m_islandFlag != true)
                           {
                              _loc9_.AddJoint(_loc7_.joint);
                              _loc7_.joint.m_islandFlag = true;
                              _loc5_ = _loc7_.other;
                              if(!(_loc5_.m_flags & b2Body.e_islandFlag))
                              {
                                 _loc13_[_loc15_ = _loc3_++] = _loc5_;
                                 _loc5_.m_flags |= b2Body.e_islandFlag;
                              }
                           }
                           _loc7_ = _loc7_.next;
                        }
                     }
                  }
                  _loc9_.Solve(param1,this.m_gravity,m_positionCorrection,this.m_allowSleep);
                  if(_loc9_.m_positionIterationCount > this.m_positionIterationCount)
                  {
                     this.m_positionIterationCount = _loc9_.m_positionIterationCount;
                  }
                  _loc4_ = 0;
                  while(_loc4_ < _loc9_.m_bodyCount)
                  {
                     _loc2_ = _loc9_.m_bodies[_loc4_];
                     if(_loc2_.IsStatic())
                     {
                        _loc2_.m_flags &= ~b2Body.e_islandFlag;
                     }
                     _loc4_++;
                  }
               }
            }
            _loc14_ = _loc14_.m_next;
         }
         _loc2_ = this.m_bodyList;
         while(_loc2_)
         {
            if(!(_loc2_.m_flags & (b2Body.e_sleepFlag | b2Body.e_frozenFlag)))
            {
               if(!_loc2_.IsStatic())
               {
                  _loc8_ = _loc2_.SynchronizeShapes();
                  if(_loc8_ == false && this.m_boundaryListener != null)
                  {
                     this.m_boundaryListener.Violation(_loc2_);
                  }
               }
            }
            _loc2_ = _loc2_.m_next;
         }
         this.m_broadPhase.Commit();
      }
      
      public function SolveTOI(param1:b2TimeStep) : void
      {
         var _loc2_:b2Body = null;
         var _loc3_:b2Shape = null;
         var _loc4_:b2Shape = null;
         var _loc5_:b2Body = null;
         var _loc6_:b2Body = null;
         var _loc7_:b2ContactEdge = null;
         var _loc8_:b2Contact = null;
         var _loc9_:b2Contact = null;
         var _loc10_:Number = NaN;
         var _loc11_:b2Body = null;
         var _loc12_:* = 0;
         var _loc13_:b2TimeStep = null;
         var _loc14_:int = 0;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:b2Body = null;
         var _loc18_:Boolean = false;
         var _loc19_:b2Island = new b2Island(this.m_bodyCount,b2Settings.b2_maxTOIContactsPerIsland,0,this.m_stackAllocator,this.m_contactListener);
         var _loc20_:int = this.m_bodyCount;
         var _loc21_:Array = new Array(_loc20_);
         _loc2_ = this.m_bodyList;
         while(_loc2_)
         {
            _loc2_.m_flags &= ~b2Body.e_islandFlag;
            _loc2_.m_sweep.t0 = 0;
            _loc2_ = _loc2_.m_next;
         }
         _loc8_ = this.m_contactList;
         while(_loc8_)
         {
            _loc8_.m_flags &= ~(b2Contact.e_toiFlag | b2Contact.e_islandFlag);
            _loc8_ = _loc8_.m_next;
         }
         while(true)
         {
            _loc9_ = null;
            _loc10_ = 1;
            _loc8_ = this.m_contactList;
            for(; _loc8_; _loc8_ = _loc8_.m_next)
            {
               if(!(_loc8_.m_flags & (b2Contact.e_slowFlag | b2Contact.e_nonSolidFlag)))
               {
                  _loc15_ = 1;
                  if(_loc8_.m_flags & b2Contact.e_toiFlag)
                  {
                     _loc15_ = _loc8_.m_toi;
                  }
                  else
                  {
                     _loc3_ = _loc8_.m_shape1;
                     _loc4_ = _loc8_.m_shape2;
                     _loc5_ = _loc3_.m_body;
                     _loc6_ = _loc4_.m_body;
                     if((_loc5_.IsStatic() || _loc5_.IsSleeping()) && (_loc6_.IsStatic() || _loc6_.IsSleeping()))
                     {
                        continue;
                     }
                     _loc16_ = _loc5_.m_sweep.t0;
                     if(_loc5_.m_sweep.t0 < _loc6_.m_sweep.t0)
                     {
                        _loc16_ = _loc6_.m_sweep.t0;
                        _loc5_.m_sweep.Advance(_loc16_);
                     }
                     else if(_loc6_.m_sweep.t0 < _loc5_.m_sweep.t0)
                     {
                        _loc16_ = _loc5_.m_sweep.t0;
                        _loc6_.m_sweep.Advance(_loc16_);
                     }
                     _loc15_ = b2TimeOfImpact.TimeOfImpact(_loc8_.m_shape1,_loc5_.m_sweep,_loc8_.m_shape2,_loc6_.m_sweep);
                     if(_loc15_ > 0 && _loc15_ < 1)
                     {
                        _loc15_ = (1 - _loc15_) * _loc16_ + _loc15_;
                        if(_loc15_ > 1)
                        {
                           _loc15_ = 1;
                        }
                     }
                     _loc8_.m_toi = _loc15_;
                     _loc8_.m_flags |= b2Contact.e_toiFlag;
                  }
                  if(Number.MIN_VALUE < _loc15_ && _loc15_ < _loc10_)
                  {
                     _loc9_ = _loc8_;
                     _loc10_ = _loc15_;
                  }
               }
            }
            if(_loc9_ == null || 1 - 100 * Number.MIN_VALUE < _loc10_)
            {
               break;
            }
            _loc3_ = _loc9_.m_shape1;
            _loc4_ = _loc9_.m_shape2;
            _loc5_ = _loc3_.m_body;
            _loc6_ = _loc4_.m_body;
            _loc5_.Advance(_loc10_);
            _loc6_.Advance(_loc10_);
            _loc9_.Update(this.m_contactListener);
            _loc9_.m_flags &= ~b2Contact.e_toiFlag;
            if(_loc9_.m_manifoldCount != 0)
            {
               _loc11_ = _loc5_;
               if(_loc11_.IsStatic())
               {
                  _loc11_ = _loc6_;
               }
               _loc19_.Clear();
               _loc12_ = 0;
               _loc21_[_loc12_] = _loc11_;
               _loc12_++;
               _loc11_.m_flags |= b2Body.e_islandFlag;
               while(_loc12_ > 0)
               {
                  _loc2_ = _loc21_[--_loc12_];
                  _loc19_.AddBody(_loc2_);
                  _loc2_.m_flags &= ~b2Body.e_sleepFlag;
                  if(!_loc2_.IsStatic())
                  {
                     _loc7_ = _loc2_.m_contactList;
                     while(_loc7_)
                     {
                        if(_loc19_.m_contactCount != _loc19_.m_contactCapacity)
                        {
                           if(!(_loc7_.contact.m_flags & (b2Contact.e_islandFlag | b2Contact.e_slowFlag | b2Contact.e_nonSolidFlag)))
                           {
                              if(_loc7_.contact.m_manifoldCount != 0)
                              {
                                 _loc19_.AddContact(_loc7_.contact);
                                 _loc7_.contact.m_flags |= b2Contact.e_islandFlag;
                                 _loc17_ = _loc7_.other;
                                 if(!(_loc17_.m_flags & b2Body.e_islandFlag))
                                 {
                                    if(_loc17_.IsStatic() == false)
                                    {
                                       _loc17_.Advance(_loc10_);
                                       _loc17_.WakeUp();
                                    }
                                    var _loc22_:Number;
                                    _loc21_[_loc22_ = _loc12_++] = _loc17_;
                                    _loc17_.m_flags |= b2Body.e_islandFlag;
                                 }
                              }
                           }
                        }
                        _loc7_ = _loc7_.next;
                     }
                  }
               }
               _loc13_ = new b2TimeStep();
               _loc13_.dt = (1 - _loc10_) * param1.dt;
               _loc13_.inv_dt = 1 / _loc13_.dt;
               _loc13_.maxIterations = param1.maxIterations;
               _loc19_.SolveTOI(_loc13_);
               _loc14_ = 0;
               while(_loc14_ < _loc19_.m_bodyCount)
               {
                  _loc2_ = _loc19_.m_bodies[_loc14_];
                  _loc2_.m_flags &= ~b2Body.e_islandFlag;
                  if(!(_loc2_.m_flags & (b2Body.e_sleepFlag | b2Body.e_frozenFlag)))
                  {
                     if(!_loc2_.IsStatic())
                     {
                        _loc18_ = _loc2_.SynchronizeShapes();
                        if(_loc18_ == false && this.m_boundaryListener != null)
                        {
                           this.m_boundaryListener.Violation(_loc2_);
                        }
                        _loc7_ = _loc2_.m_contactList;
                        while(_loc7_)
                        {
                           _loc7_.contact.m_flags &= ~b2Contact.e_toiFlag;
                           _loc7_ = _loc7_.next;
                        }
                     }
                  }
                  _loc14_++;
               }
               _loc14_ = 0;
               while(_loc14_ < _loc19_.m_contactCount)
               {
                  _loc8_ = _loc19_.m_contacts[_loc14_];
                  _loc8_.m_flags &= ~(b2Contact.e_toiFlag | b2Contact.e_islandFlag);
                  _loc14_++;
               }
               this.m_broadPhase.Commit();
            }
         }
      }
      
      public function DrawJoint(param1:b2Joint) : void
      {
         var _loc2_:b2PulleyJoint = null;
         var _loc3_:b2Vec2 = null;
         var _loc4_:b2Vec2 = null;
         var _loc5_:b2Body = param1.m_body1;
         var _loc6_:b2Body = param1.m_body2;
         var _loc7_:b2XForm = _loc5_.m_xf;
         var _loc8_:b2XForm = _loc6_.m_xf;
         var _loc9_:b2Vec2 = _loc7_.position;
         var _loc10_:b2Vec2 = _loc8_.position;
         var _loc11_:b2Vec2 = param1.GetAnchor1();
         var _loc12_:b2Vec2 = param1.GetAnchor2();
         var _loc13_:b2Color = s_jointColor;
         switch(param1.m_type)
         {
            case b2Joint.e_distanceJoint:
               this.m_debugDraw.DrawSegment(_loc11_,_loc12_,_loc13_);
               break;
            case b2Joint.e_pulleyJoint:
               _loc2_ = param1 as b2PulleyJoint;
               _loc3_ = _loc2_.GetGroundAnchor1();
               _loc4_ = _loc2_.GetGroundAnchor2();
               this.m_debugDraw.DrawSegment(_loc3_,_loc11_,_loc13_);
               this.m_debugDraw.DrawSegment(_loc4_,_loc12_,_loc13_);
               this.m_debugDraw.DrawSegment(_loc3_,_loc4_,_loc13_);
               break;
            case b2Joint.e_mouseJoint:
               this.m_debugDraw.DrawSegment(_loc11_,_loc12_,_loc13_);
               break;
            default:
               if(_loc5_ != this.m_groundBody)
               {
                  this.m_debugDraw.DrawSegment(_loc9_,_loc11_,_loc13_);
               }
               this.m_debugDraw.DrawSegment(_loc11_,_loc12_,_loc13_);
               if(_loc6_ != this.m_groundBody)
               {
                  this.m_debugDraw.DrawSegment(_loc10_,_loc12_,_loc13_);
               }
         }
      }
      
      public function DrawShape(param1:b2Shape, param2:b2XForm, param3:b2Color, param4:Boolean) : void
      {
         var _loc5_:b2CircleShape = null;
         var _loc6_:b2Vec2 = null;
         var _loc7_:Number = NaN;
         var _loc8_:b2Vec2 = null;
         var _loc9_:int = 0;
         var _loc10_:b2PolygonShape = null;
         var _loc11_:int = 0;
         var _loc12_:Array = null;
         var _loc13_:Array = null;
         var _loc14_:Array = null;
         var _loc15_:b2Color = s_coreColor;
         switch(param1.m_type)
         {
            case b2Shape.e_circleShape:
               _loc5_ = param1 as b2CircleShape;
               _loc6_ = b2Math.b2MulX(param2,_loc5_.m_localPosition);
               _loc7_ = _loc5_.m_radius;
               _loc8_ = param2.R.col1;
               this.m_debugDraw.DrawSolidCircle(_loc6_,_loc7_,_loc8_,param3);
               if(param4)
               {
                  this.m_debugDraw.DrawCircle(_loc6_,_loc7_ - b2Settings.b2_toiSlop,_loc15_);
               }
               break;
            case b2Shape.e_polygonShape:
               _loc10_ = param1 as b2PolygonShape;
               _loc11_ = _loc10_.GetVertexCount();
               _loc12_ = _loc10_.GetVertices();
               _loc13_ = new Array(b2Settings.b2_maxPolygonVertices);
               _loc9_ = 0;
               while(_loc9_ < _loc11_)
               {
                  _loc13_[_loc9_] = b2Math.b2MulX(param2,_loc12_[_loc9_]);
                  _loc9_++;
               }
               this.m_debugDraw.DrawSolidPolygon(_loc13_,_loc11_,param3);
               if(param4)
               {
                  _loc14_ = _loc10_.GetCoreVertices();
                  _loc9_ = 0;
                  while(_loc9_ < _loc11_)
                  {
                     _loc13_[_loc9_] = b2Math.b2MulX(param2,_loc14_[_loc9_]);
                     _loc9_++;
                  }
                  this.m_debugDraw.DrawPolygon(_loc13_,_loc11_,_loc15_);
               }
         }
      }
      
      public function DrawDebugData() : void
      {
         var _loc1_:int = 0;
         var _loc2_:b2Body = null;
         var _loc3_:b2Shape = null;
         var _loc4_:b2Joint = null;
         var _loc5_:b2BroadPhase = null;
         var _loc6_:b2XForm = null;
         var _loc7_:* = false;
         var _loc8_:uint = 0;
         var _loc9_:b2Pair = null;
         var _loc10_:b2Proxy = null;
         var _loc11_:b2Proxy = null;
         var _loc12_:b2Vec2 = null;
         var _loc13_:b2Vec2 = null;
         var _loc14_:b2Proxy = null;
         var _loc15_:b2PolygonShape = null;
         var _loc16_:b2OBB = null;
         var _loc17_:b2Vec2 = null;
         var _loc18_:b2Mat22 = null;
         var _loc19_:b2Vec2 = null;
         var _loc20_:Number = NaN;
         if(this.m_debugDraw == null)
         {
            return;
         }
         this.m_debugDraw.m_sprite.graphics.clear();
         var _loc21_:uint = this.m_debugDraw.GetFlags();
         var _loc22_:b2Vec2 = new b2Vec2();
         var _loc23_:b2Vec2 = new b2Vec2();
         var _loc24_:b2Vec2 = new b2Vec2();
         var _loc25_:b2Color = new b2Color(0,0,0);
         var _loc26_:b2AABB = new b2AABB();
         var _loc27_:b2AABB = new b2AABB();
         var _loc28_:Array = [new b2Vec2(),new b2Vec2(),new b2Vec2(),new b2Vec2()];
         if(_loc21_ & b2DebugDraw.e_shapeBit)
         {
            _loc7_ = (_loc21_ & b2DebugDraw.e_coreShapeBit) == b2DebugDraw.e_coreShapeBit;
            _loc2_ = this.m_bodyList;
            while(_loc2_)
            {
               _loc6_ = _loc2_.m_xf;
               _loc3_ = _loc2_.GetShapeList();
               while(_loc3_)
               {
                  if(_loc2_.IsStatic())
                  {
                     this.DrawShape(_loc3_,_loc6_,new b2Color(0.5,0.9,0.5),_loc7_);
                  }
                  else if(_loc2_.IsSleeping())
                  {
                     this.DrawShape(_loc3_,_loc6_,new b2Color(0.5,0.5,0.9),_loc7_);
                  }
                  else
                  {
                     this.DrawShape(_loc3_,_loc6_,new b2Color(0.9,0.9,0.9),_loc7_);
                  }
                  _loc3_ = _loc3_.m_next;
               }
               _loc2_ = _loc2_.m_next;
            }
         }
         if(_loc21_ & b2DebugDraw.e_jointBit)
         {
            _loc4_ = this.m_jointList;
            while(_loc4_)
            {
               this.DrawJoint(_loc4_);
               _loc4_ = _loc4_.m_next;
            }
         }
         if(_loc21_ & b2DebugDraw.e_pairBit)
         {
            _loc5_ = this.m_broadPhase;
            _loc22_.Set(1 / _loc5_.m_quantizationFactor.x,1 / _loc5_.m_quantizationFactor.y);
            _loc25_.Set(0.9,0.9,0.3);
            _loc1_ = 0;
            while(_loc1_ < b2Pair.b2_tableCapacity)
            {
               _loc8_ = uint(_loc5_.m_pairManager.m_hashTable[_loc1_]);
               while(_loc8_ != b2Pair.b2_nullPair)
               {
                  _loc9_ = _loc5_.m_pairManager.m_pairs[_loc8_];
                  _loc10_ = _loc5_.m_proxyPool[_loc9_.proxyId1];
                  _loc11_ = _loc5_.m_proxyPool[_loc9_.proxyId2];
                  _loc26_.lowerBound.x = _loc5_.m_worldAABB.lowerBound.x + _loc22_.x * _loc5_.m_bounds[0][_loc10_.lowerBounds[0]].value;
                  _loc26_.lowerBound.y = _loc5_.m_worldAABB.lowerBound.y + _loc22_.y * _loc5_.m_bounds[1][_loc10_.lowerBounds[1]].value;
                  _loc26_.upperBound.x = _loc5_.m_worldAABB.lowerBound.x + _loc22_.x * _loc5_.m_bounds[0][_loc10_.upperBounds[0]].value;
                  _loc26_.upperBound.y = _loc5_.m_worldAABB.lowerBound.y + _loc22_.y * _loc5_.m_bounds[1][_loc10_.upperBounds[1]].value;
                  _loc27_.lowerBound.x = _loc5_.m_worldAABB.lowerBound.x + _loc22_.x * _loc5_.m_bounds[0][_loc11_.lowerBounds[0]].value;
                  _loc27_.lowerBound.y = _loc5_.m_worldAABB.lowerBound.y + _loc22_.y * _loc5_.m_bounds[1][_loc11_.lowerBounds[1]].value;
                  _loc27_.upperBound.x = _loc5_.m_worldAABB.lowerBound.x + _loc22_.x * _loc5_.m_bounds[0][_loc11_.upperBounds[0]].value;
                  _loc27_.upperBound.y = _loc5_.m_worldAABB.lowerBound.y + _loc22_.y * _loc5_.m_bounds[1][_loc11_.upperBounds[1]].value;
                  _loc23_.x = 0.5 * (_loc26_.lowerBound.x + _loc26_.upperBound.x);
                  _loc23_.y = 0.5 * (_loc26_.lowerBound.y + _loc26_.upperBound.y);
                  _loc24_.x = 0.5 * (_loc27_.lowerBound.x + _loc27_.upperBound.x);
                  _loc24_.y = 0.5 * (_loc27_.lowerBound.y + _loc27_.upperBound.y);
                  this.m_debugDraw.DrawSegment(_loc23_,_loc24_,_loc25_);
                  _loc8_ = _loc9_.next;
               }
               _loc1_++;
            }
         }
         if(_loc21_ & b2DebugDraw.e_aabbBit)
         {
            _loc5_ = this.m_broadPhase;
            _loc12_ = _loc5_.m_worldAABB.lowerBound;
            _loc13_ = _loc5_.m_worldAABB.upperBound;
            _loc22_.Set(1 / _loc5_.m_quantizationFactor.x,1 / _loc5_.m_quantizationFactor.y);
            _loc25_.Set(0.9,0.3,0.9);
            _loc1_ = 0;
            while(_loc1_ < b2Settings.b2_maxProxies)
            {
               _loc14_ = _loc5_.m_proxyPool[_loc1_];
               if(_loc14_.IsValid() != false)
               {
                  _loc26_.lowerBound.x = _loc12_.x + _loc22_.x * _loc5_.m_bounds[0][_loc14_.lowerBounds[0]].value;
                  _loc26_.lowerBound.y = _loc12_.y + _loc22_.y * _loc5_.m_bounds[1][_loc14_.lowerBounds[1]].value;
                  _loc26_.upperBound.x = _loc12_.x + _loc22_.x * _loc5_.m_bounds[0][_loc14_.upperBounds[0]].value;
                  _loc26_.upperBound.y = _loc12_.y + _loc22_.y * _loc5_.m_bounds[1][_loc14_.upperBounds[1]].value;
                  _loc28_[0].Set(_loc26_.lowerBound.x,_loc26_.lowerBound.y);
                  _loc28_[1].Set(_loc26_.upperBound.x,_loc26_.lowerBound.y);
                  _loc28_[2].Set(_loc26_.upperBound.x,_loc26_.upperBound.y);
                  _loc28_[3].Set(_loc26_.lowerBound.x,_loc26_.upperBound.y);
                  this.m_debugDraw.DrawPolygon(_loc28_,4,_loc25_);
               }
               _loc1_++;
            }
            _loc28_[0].Set(_loc12_.x,_loc12_.y);
            _loc28_[1].Set(_loc13_.x,_loc12_.y);
            _loc28_[2].Set(_loc13_.x,_loc13_.y);
            _loc28_[3].Set(_loc12_.x,_loc13_.y);
            this.m_debugDraw.DrawPolygon(_loc28_,4,new b2Color(0.3,0.9,0.9));
         }
         if(_loc21_ & b2DebugDraw.e_obbBit)
         {
            _loc25_.Set(0.5,0.3,0.5);
            _loc2_ = this.m_bodyList;
            while(_loc2_)
            {
               _loc6_ = _loc2_.m_xf;
               _loc3_ = _loc2_.GetShapeList();
               while(_loc3_)
               {
                  if(_loc3_.m_type == b2Shape.e_polygonShape)
                  {
                     _loc15_ = _loc3_ as b2PolygonShape;
                     _loc16_ = _loc15_.GetOBB();
                     _loc17_ = _loc16_.extents;
                     _loc28_[0].Set(-_loc17_.x,-_loc17_.y);
                     _loc28_[1].Set(_loc17_.x,-_loc17_.y);
                     _loc28_[2].Set(_loc17_.x,_loc17_.y);
                     _loc28_[3].Set(-_loc17_.x,_loc17_.y);
                     _loc1_ = 0;
                     while(_loc1_ < 4)
                     {
                        _loc18_ = _loc16_.R;
                        _loc19_ = _loc28_[_loc1_];
                        _loc20_ = _loc16_.center.x + (_loc18_.col1.x * _loc19_.x + _loc18_.col2.x * _loc19_.y);
                        _loc28_[_loc1_].y = _loc16_.center.y + (_loc18_.col1.y * _loc19_.x + _loc18_.col2.y * _loc19_.y);
                        _loc28_[_loc1_].x = _loc20_;
                        _loc18_ = _loc6_.R;
                        _loc20_ = _loc6_.position.x + (_loc18_.col1.x * _loc19_.x + _loc18_.col2.x * _loc19_.y);
                        _loc28_[_loc1_].y = _loc6_.position.y + (_loc18_.col1.y * _loc19_.x + _loc18_.col2.y * _loc19_.y);
                        _loc28_[_loc1_].x = _loc20_;
                        _loc1_++;
                     }
                     this.m_debugDraw.DrawPolygon(_loc28_,4,_loc25_);
                  }
                  _loc3_ = _loc3_.m_next;
               }
               _loc2_ = _loc2_.m_next;
            }
         }
         if(_loc21_ & b2DebugDraw.e_centerOfMassBit)
         {
            _loc2_ = this.m_bodyList;
            while(_loc2_)
            {
               _loc6_ = s_xf;
               _loc6_.R = _loc2_.m_xf.R;
               _loc6_.position = _loc2_.GetWorldCenter();
               this.m_debugDraw.DrawXForm(_loc6_);
               _loc2_ = _loc2_.m_next;
            }
         }
      }
   }
}

